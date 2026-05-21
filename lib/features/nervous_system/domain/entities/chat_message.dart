import 'package:equatable/equatable.dart';

class ChatMessage extends Equatable {
  final String id;
  final String sender;
  final String text;
  final DateTime timestamp;

  const ChatMessage({
    required this.id,
    required this.sender,
    required this.text,
    required this.timestamp,
  });

  @override
  List<Object?> get props => <Object?>[id, sender, text, timestamp];
}
