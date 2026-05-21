import 'package:equatable/equatable.dart';

import '../../../domain/entities/chat_message.dart';

class ChatState extends Equatable {
  final List<ChatMessage> messages;
  final bool isSending;
  final String? errorMessage;

  const ChatState({
    required this.messages,
    required this.isSending,
    this.errorMessage,
  });

  factory ChatState.initial() {
    return const ChatState(
      messages: <ChatMessage>[],
      isSending: false,
    );
  }

  ChatState copyWith({
    List<ChatMessage>? messages,
    bool? isSending,
    String? errorMessage,
  }) {
    return ChatState(
      messages: messages ?? this.messages,
      isSending: isSending ?? this.isSending,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => <Object?>[messages, isSending, errorMessage];
}
