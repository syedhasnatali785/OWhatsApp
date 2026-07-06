import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../core/database/database_service.dart';
import '../core/notifications/notification_service.dart';
import '../models/chat_message.dart';

// Ye StateNotifierProvider list of ChatMessage manage karega ek specific peer k sath.
// Alternative: StreamProvider bhi use ho sakta hai agar SQLite me stream support ho,
// lakin SQLite manual queries pe kaam karta hai isliye StateNotifier theek hai.
class ChatNotifier extends StateNotifier<List<ChatMessage>> {
  final String peerId;
  final DatabaseService _db = DatabaseService.instance;

  ChatNotifier(this.peerId) : super([]) {
    _loadMessages();
  }

  // Database se messages nikal kar state me daalna.
  Future<void> _loadMessages() async {
    final messages = await _db.getMessages(peerId);
    state = messages;
  }

  // Naya message bhejna.
  Future<void> sendMessage(ChatMessage message) async {
    // 1. Database me save karna
    await _db.insertMessage(message);
    // 2. UI ko update karna
    state = [...state, message];
  }

  // Incoming message receive karna (P2P Service ya Firestore k zariye jab aaye).
  Future<void> receiveMessage(ChatMessage message) async {
    // 1. Check duplicate to prevent double insertion in UI/DB
    if (state.any((m) => m.id == message.id)) return;

    // 2. Database me save karna
    await _db.insertMessage(message);
    
    // 3. UI state update karna
    state = [...state, message];
    
    // 4. Background notification bhejna (agar message peer se ho na k humari taraf se)
    // P2P me peerId aur internet me Firebase uid
    if (message.senderId != 'me') {
      await NotificationService().showNotification(
        id: message.id.hashCode,
        title: "New Message",
        body: message.text,
      );
    }
  }
}

// Ye provider parameterized hai ta k har peerId ka apna alag state ban sake.
final chatProvider =
    StateNotifierProvider.family<ChatNotifier, List<ChatMessage>, String>(
      (ref, peerId) => ChatNotifier(peerId),
    );
