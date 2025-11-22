import 'package:cactus/cactus.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'chat_state.freezed.dart';

@freezed
class ChatState with _$ChatState {
  const factory ChatState({
    @Default([]) List<ChatMessage> messages,
    @Default(false) bool isGenerating,
    @Default(false) bool isModelInitialized,
    @Default(false) bool isDownloading,
    @Default(0.0) double downloadProgress,
    @Default('') String downloadStatus,
    String? error,
  }) = _ChatState;
}

