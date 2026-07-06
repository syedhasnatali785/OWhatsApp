import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import '../../core/database/database_service.dart';
import '../../providers/auth_provider.dart';

// Recent Chats Provider jo SQLite se user conversations nikalta hai.
final recentChatsProvider = FutureProvider.autoDispose<List<Map<String, dynamic>>>((ref) async {
  final currentUser = FirebaseAuth.instance.currentUser;
  final myId = currentUser?.uid ?? 'me';
  return DatabaseService.instance.getRecentChats(myId);
});

// Main Chats List Screen (WhatsApp Home Screen jesi)
class ChatsListScreen extends ConsumerStatefulWidget {
  const ChatsListScreen({super.key});

  @override
  ConsumerState<ChatsListScreen> createState() => _ChatsListScreenState();
}

class _ChatsListScreenState extends ConsumerState<ChatsListScreen> {
  
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Screen active hone pe list refresh karo.
    ref.invalidate(recentChatsProvider);
  }

  String _formatTimestamp(int milliseconds) {
    final dateTime = DateTime.fromMillisecondsSinceEpoch(milliseconds);
    final now = DateTime.now();
    if (dateTime.day == now.day && dateTime.month == now.month && dateTime.year == now.year) {
      return DateFormat('hh:mm a').format(dateTime);
    }
    return DateFormat('dd/MM/yyyy').format(dateTime);
  }

  // Floating Action Button press hone pe bottom sheet dikhana
  void _showNewChatMenu() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(24),
              topRight: Radius.circular(24),
            ),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 50,
                  height: 5,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                "Start Conversation",
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF006A4E),
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              // Option 1: Internet Chat (Contacts)
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF006A4E).withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.cloud_sync, color: Color(0xFF006A4E)),
                ),
                title: const Text("New Internet Chat", style: TextStyle(fontWeight: FontWeight.bold)),
                subtitle: const Text("Chat with registered app contacts"),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () {
                  Navigator.pop(context);
                  context.push('/contacts');
                },
              ),
              const Divider(height: 20),
              // Option 2: P2P Local WiFi Chat
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.blue.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.wifi_tethering, color: Colors.blue),
                ),
                title: const Text("Pair via Wi-Fi (Offline)", style: TextStyle(fontWeight: FontWeight.bold)),
                subtitle: const Text("Discover and chat without internet"),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () {
                  Navigator.pop(context);
                  context.push('/pairing');
                },
              ),
              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final recentChatsAsync = ref.watch(recentChatsProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          "OWhatsApp",
          style: TextStyle(
            color: Color(0xFF006A4E),
            fontWeight: FontWeight.bold,
            fontSize: 22,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search, color: Color(0xFF006A4E)),
            onPressed: () {},
          ),
          IconButton(
            icon: const Icon(Icons.more_vert, color: Color(0xFF006A4E)),
            onPressed: () {},
          ),
        ],
      ),
      body: recentChatsAsync.when(
        data: (chats) {
          if (chats.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.chat_bubble_outline, size: 80, color: Colors.grey.shade400),
                  const SizedBox(height: 16),
                  Text(
                    "No conversations yet",
                    style: TextStyle(fontSize: 18, color: Colors.grey.shade600, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "Tap the chat icon below to start chatting!",
                    style: TextStyle(color: Colors.grey.shade500),
                  ),
                ],
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            itemCount: chats.length,
            separatorBuilder: (context, index) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final chat = chats[index];
              final String id = chat['id'];
              final String name = chat['name'];
              final String? picUrl = chat['profilePicUrl'];
              final String lastMsg = chat['lastMessage'] ?? '';
              final int lastMsgTime = chat['lastMessageTime'] ?? 0;
              
              // Agar user id standard Firebase uid size ki hai to ye internet chat hai.
              final bool isInternet = id.length > 20;

              return ListTile(
                contentPadding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
                leading: CircleAvatar(
                  radius: 28,
                  backgroundColor: isInternet ? Colors.orange.shade100 : Colors.green.shade100,
                  backgroundImage: picUrl != null ? NetworkImage(picUrl) : null,
                  child: picUrl == null
                      ? Icon(
                          isInternet ? Icons.cloud : Icons.wifi_tethering,
                          color: isInternet ? Colors.orange : Colors.green,
                        )
                      : null,
                ),
                title: Text(
                  name,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                subtitle: Padding(
                  padding: const EdgeInsets.only(top: 4.0),
                  child: Text(
                    lastMsg,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                ),
                trailing: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      _formatTimestamp(lastMsgTime),
                      style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
                    ),
                    const SizedBox(height: 4),
                    if (isInternet)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.orange.shade50,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Text("Internet", style: TextStyle(color: Colors.orange, fontSize: 10, fontWeight: FontWeight.bold)),
                      ),
                  ],
                ),
                onTap: () {
                  // Navigate to chat screen.
                  context.push('/chat/$id?type=${isInternet ? "internet" : "p2p"}');
                },
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator(color: Color(0xFF006A4E))),
        error: (err, stack) => Center(child: Text("Error: $err", style: const TextStyle(color: Colors.red))),
      ),
      
      // WhatsApp style Floating Action Button
      floatingActionButton: FloatingActionButton(
        onPressed: _showNewChatMenu,
        backgroundColor: const Color(0xFF006A4E),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: const Icon(Icons.chat, color: Colors.white),
      ),
    );
  }
}
