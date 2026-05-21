import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/entities/chat_message.dart';
import 'chat_event.dart';
import 'chat_state.dart';

class ChatBloc extends Bloc<ChatEvent, ChatState> {
  final FirebaseFirestore _firestore;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _chatSubscription;

  ChatBloc({required FirebaseFirestore firestore})
      : _firestore = firestore,
        super(ChatState.initial()) {
    on<LoadChatMessages>(_onLoadMessages);
    on<ChatMessagesUpdated>(_onMessagesUpdated);
    on<SendChatMessage>(_onSendMessage);
  }

  void _onLoadMessages(LoadChatMessages event, Emitter<ChatState> emit) {
    _chatSubscription?.cancel();

    // Query the last 50 messages ordered by timestamp ascending
    final Query<Map<String, dynamic>> query = _firestore
        .collection('chats')
        .orderBy('timestamp', descending: false)
        .limit(50);

    _chatSubscription = query
        .snapshots()
        .listen((QuerySnapshot<Map<String, dynamic>> snapshot) {
      final List<ChatMessage> messages = <ChatMessage>[];

      for (final QueryDocumentSnapshot<Map<String, dynamic>> doc
          in snapshot.docs) {
        final Map<String, dynamic> data = doc.data();
        final String id = doc.id;
        final String sender = data['sender'] as String? ?? 'System';
        final String text = data['text'] as String? ?? '';

        final Object? timestampObj = data['timestamp'];
        DateTime timestamp = DateTime.now();
        if (timestampObj is Timestamp) {
          timestamp = timestampObj.toDate();
        } else if (timestampObj is String) {
          timestamp = DateTime.tryParse(timestampObj) ?? DateTime.now();
        }

        messages.add(ChatMessage(
          id: id,
          sender: sender,
          text: text,
          timestamp: timestamp,
        ));
      }

      add(ChatMessagesUpdated(messages: messages));
    });
  }

  void _onMessagesUpdated(ChatMessagesUpdated event, Emitter<ChatState> emit) {
    emit(state.copyWith(
      messages: event.messages,
      isSending: false,
    ));
  }

  Future<void> _onSendMessage(
      SendChatMessage event, Emitter<ChatState> emit) async {
    if (event.text.trim().isEmpty) {
      return;
    }

    emit(state.copyWith(isSending: true));

    try {
      final CollectionReference<Map<String, dynamic>> chatCollection =
          _firestore.collection('chats');

      await chatCollection.add(<String, dynamic>{
        'sender': event.sender,
        'text': event.text,
        'timestamp': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      emit(state.copyWith(
        isSending: false,
        errorMessage: 'Failed to send message.',
      ));
    }
  }

  @override
  Future<void> close() {
    _chatSubscription?.cancel();
    return super.close();
  }
}
