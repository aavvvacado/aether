import 'package:equatable/equatable.dart';

import '../../../domain/entities/chat_message.dart';

abstract class ChatEvent extends Equatable {
  const ChatEvent();

  @override
  List<Object?> get props => <Object?>[];
}

class LoadChatMessages extends ChatEvent {
  const LoadChatMessages();
}

class ChatMessagesUpdated extends ChatEvent {
  final List<ChatMessage> messages;

  const ChatMessagesUpdated({required this.messages});

  @override
  List<Object?> get props => <Object?>[messages];
}

class SendChatMessage extends ChatEvent {
  final String sender;
  final String text;

  const SendChatMessage({
    required this.sender,
    required this.text,
  });

  @override
  List<Object?> get props => <Object?>[sender, text];
}
