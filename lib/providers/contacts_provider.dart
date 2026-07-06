import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../core/database/database_service.dart';
import '../models/chat_user.dart';

// Ye class sab saved contacts (users) ko manage karegi database se.
class ContactsNotifier extends StateNotifier<List<ChatUser>> {
  final DatabaseService _db = DatabaseService.instance;

  ContactsNotifier() : super([]) {
    loadContacts();
  }

  Future<void> loadContacts() async {
    final users = await _db.getUsers();
    state = users;
  }

  Future<void> addContact(ChatUser user) async {
    await _db.insertUser(user);
    state = [...state, user];
  }
}

// Provider ko app k kisi bhi hisse me call kar sakte hain.
final contactsProvider = StateNotifierProvider<ContactsNotifier, List<ChatUser>>((ref) {
  return ContactsNotifier();
});
