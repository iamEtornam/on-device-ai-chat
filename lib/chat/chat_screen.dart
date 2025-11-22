import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:on_device_app/chat/chat_provider.dart';
import 'package:on_device_app/chat/message_bubble.dart';

class ChatScreen extends HookConsumerWidget {
  const ChatScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final chatState = ref.watch(chatNotifierProvider);
    final textController = useTextEditingController();
    final scrollController = useScrollController();

    // Auto-scroll to bottom on new message
    useEffect(() {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (scrollController.hasClients) {
          scrollController.animateTo(
            scrollController.position.maxScrollExtent,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut,
          );
        }
      });
      return null;
    }, [chatState.messages.length]); // Scroll on new messages

    return Scaffold(
      appBar: AppBar(
        title: const Text('On-Device Chat'),
        actions: [
          if (chatState.isDownloading)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Center(
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    value: chatState.downloadProgress > 0 ? chatState.downloadProgress : null,
                    strokeWidth: 2,
                  ),
                ),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: () => ref.read(chatNotifierProvider.notifier).clearChat(),
            )
        ],
      ),
      body: Column(
        children: [
          if (!chatState.isModelInitialized && !chatState.isDownloading)
            Expanded(
              child: Center(
                child: FilledButton(
                  onPressed: () {
                    ref.read(chatNotifierProvider.notifier).initializeModel();
                  },
                  child: const Text('Initialize Model (qwen3-0.6)'),
                ),
              ),
            )
          else if (chatState.isDownloading)
             Expanded(
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text("Downloading Model..."),
                    const SizedBox(height: 10),
                    Text(chatState.downloadStatus),
                    const SizedBox(height: 10),
                    if (chatState.downloadProgress > 0)
                      LinearProgressIndicator(value: chatState.downloadProgress),
                    if (chatState.downloadProgress > 0)
                      Text("${(chatState.downloadProgress * 100).toStringAsFixed(1)}%"),
                  ],
                ),
              ),
            )
          else
            Expanded(
              child: chatState.messages.isEmpty 
              ? Center(
                  child: Text(
                    'Start a conversation', 
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: Colors.grey),
                  ),
                )
              : ListView.builder(
                  controller: scrollController,
                  padding: const EdgeInsets.all(8),
                  itemCount: chatState.messages.length,
                  itemBuilder: (context, index) {
                    final message = chatState.messages[index];
                    return MessageBubble(message: message);
                  },
                ),
            ),
            
          if (chatState.error != null)
            Container(
               width: double.infinity,
               padding: const EdgeInsets.all(8),
               color: Colors.red.withOpacity(0.1),
               child: SelectableText(chatState.error!, style: const TextStyle(color: Colors.red)),
            ),
            
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: SafeArea(
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: textController,
                      decoration: const InputDecoration(
                        hintText: 'Type a message...',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.all(Radius.circular(24)),
                        ),
                        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      ),
                      enabled: chatState.isModelInitialized && !chatState.isGenerating,
                      onSubmitted: (_) {
                          final content = textController.text;
                          textController.clear();
                          ref.read(chatNotifierProvider.notifier).sendMessage(content);
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    onPressed: chatState.isModelInitialized && !chatState.isGenerating
                        ? () {
                            final content = textController.text;
                            textController.clear();
                            ref.read(chatNotifierProvider.notifier).sendMessage(content);
                          }
                        : null,
                    icon: chatState.isGenerating 
                       ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                       : const Icon(Icons.send),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

