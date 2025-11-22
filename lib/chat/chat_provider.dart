import 'package:cactus/cactus.dart';
import 'package:on_device_app/providers/cactus_provider.dart';
import 'package:on_device_app/chat/chat_state.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'chat_provider.g.dart';

@riverpod
class ChatNotifier extends _$ChatNotifier {
  @override
  ChatState build() {
    return const ChatState();
  }

  Future<void> initializeModel({String modelSlug = "qwen3-0.6"}) async {
    final lm = ref.read(cactusLMProvider);
    
    try {
      state = state.copyWith(isDownloading: true, error: null, downloadStatus: 'Starting download...');
      
      await lm.downloadModel(
        model: modelSlug,
        downloadProcessCallback: (progress, status, isError) {
          if (isError) {
             state = state.copyWith(error: "Download failed: $status", isDownloading: false);
          } else {
             state = state.copyWith(
               downloadProgress: progress ?? 0.0,
               downloadStatus: status,
             );
          }
        },
      );
      
      state = state.copyWith(isDownloading: false, downloadStatus: "Initializing model...");
      await lm.initializeModel();
      state = state.copyWith(isModelInitialized: true, downloadStatus: "Ready");
      
    } catch (e) {
      state = state.copyWith(
        error: e.toString(),
        isDownloading: false,
        isModelInitialized: false,
      );
    }
  }

  Future<void> sendMessage(String content) async {
    if (content.trim().isEmpty) return;
    
    final lm = ref.read(cactusLMProvider);
    
    // Add user message
    final userMessage = ChatMessage(role: "user", content: content);
    final updatedMessages = [...state.messages, userMessage];
    
    state = state.copyWith(
      messages: updatedMessages,
      isGenerating: true,
      error: null,
    );

    try {
      // Add placeholder for assistant
      final messagesWithAssistant = [...updatedMessages, ChatMessage(role: "assistant", content: "")];
      state = state.copyWith(messages: messagesWithAssistant);

      // Stream completion
      final streamResult = await lm.generateCompletionStream(
        messages: updatedMessages,
      );
      
      StringBuffer responseBuffer = StringBuffer();
      
      await for (final chunk in streamResult.stream) {
        responseBuffer.write(chunk);
        
        // Update the last message (assistant's)
        final currentMessages = List<ChatMessage>.from(state.messages);
        if (currentMessages.isNotEmpty && currentMessages.last.role == "assistant") {
          currentMessages.last = ChatMessage(role: "assistant", content: responseBuffer.toString());
          state = state.copyWith(messages: currentMessages);
        }
      }
      
    } catch (e) {
      state = state.copyWith(error: "Generation failed: $e");
    } finally {
      state = state.copyWith(isGenerating: false);
    }
  }
  
  void clearChat() {
    state = state.copyWith(messages: []);
  }
}

