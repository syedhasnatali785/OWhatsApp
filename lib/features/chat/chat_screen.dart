import 'dart:convert';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nearby_connections/nearby_connections.dart';
import 'package:uuid/uuid.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../core/network/p2p_service.dart';
import '../../core/network/firebase_service.dart';
import '../../models/chat_message.dart';
import '../../models/chat_user.dart';
import '../../providers/chat_provider.dart';
import '../../providers/contacts_provider.dart';

// Premium Chat Screen jisme P2P WiFi chat aur Firestore real-time internet chat dono integrated hain.
class ChatScreen extends ConsumerStatefulWidget {
  final String peerId;
  final bool isInternetChat;

  const ChatScreen({
    super.key,
    required this.peerId,
    this.isInternetChat = false,
  });

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final P2PService _p2pService = P2PService();
  final TextEditingController _msgController = TextEditingController();
  final Uuid _uuid = const Uuid();
  
  bool _isPeerTyping = false; // Samne wala type kar raha hai ya nahi?
  
  // AnimatedList ko control karne k liye key chahiye hoti hai.
  final GlobalKey<AnimatedListState> _listKey = GlobalKey<AnimatedListState>();
  int _messagesLength = 0; // Puranay messages track karne k liye.

  StreamSubscription? _messagesSubscription;
  StreamSubscription? _typingSubscription;

  // Internet chat k liye dynamic chatId calculation
  String get _chatId {
    final myUid = FirebaseAuth.instance.currentUser?.uid ?? 'unknown';
    final ids = [myUid, widget.peerId]..sort();
    return ids.join('_');
  }

  @override
  void initState() {
    super.initState();
    if (widget.isInternetChat) {
      // --- Firestore (Internet) Mode ---
      // 1. Listen to messages stream
      _messagesSubscription = FirebaseService()
          .getFirestoreMessagesStream(_chatId)
          .listen((firestoreMsgs) {
        for (var msg in firestoreMsgs) {
          if (mounted) {
            ref.read(chatProvider(widget.peerId).notifier).receiveMessage(msg);
          }
        }
      });

      // 2. Listen to typing stream
      _typingSubscription = FirebaseService()
          .getTypingStatusStream(_chatId, widget.peerId)
          .listen((isTyping) {
        if (mounted) {
          setState(() {
            _isPeerTyping = isTyping;
          });
        }
      });
    } else {
      // --- Nearby Connections (P2P WiFi) Mode ---
      _p2pService.acceptConnection(widget.peerId, (id, payload) {
        if (payload.type == PayloadType.BYTES) {
          String data = String.fromCharCodes(payload.bytes!);
          
          // JSON parse kar k check karenge k ye message hai ya typing signal.
          try {
            var decoded = jsonDecode(data);
            if (decoded['type'] == 'typing') {
              setState(() => _isPeerTyping = decoded['status']);
            } else if (decoded['type'] == 'message') {
              // Typing khatam.
              setState(() => _isPeerTyping = false);
              
              final newMsg = ChatMessage(
                id: _uuid.v4(),
                senderId: id,
                receiverId: 'me',
                text: decoded['text'],
                timestamp: DateTime.now(),
                status: 'delivered',
              );
              ref.read(chatProvider(widget.peerId).notifier).receiveMessage(newMsg);
            }
          } catch (e) {
            // Plain text backup
            final newMsg = ChatMessage(
              id: _uuid.v4(),
              senderId: id,
              receiverId: 'me',
              text: data,
              timestamp: DateTime.now(),
              status: 'delivered',
            );
            ref.read(chatProvider(widget.peerId).notifier).receiveMessage(newMsg);
          }
        }
      });
    }
  }

  // Jab user keyboard pe kuch type kare to signal bhejo.
  void _onTypingChanged(String text) {
    if (widget.isInternetChat) {
      final myUid = FirebaseAuth.instance.currentUser?.uid ?? 'unknown';
      FirebaseService().setTypingStatus(_chatId, myUid, text.isNotEmpty);
    } else {
      String payload = jsonEncode({"type": "typing", "status": text.isNotEmpty});
      _p2pService.sendMessage(widget.peerId, payload);
    }
  }

  void _sendMessage() async {
    String text = _msgController.text;
    if (text.isNotEmpty) {
      final myUid = FirebaseAuth.instance.currentUser?.uid ?? 'me';
      
      final msg = ChatMessage(
        id: _uuid.v4(),
        senderId: myUid,
        receiverId: widget.peerId,
        text: text,
        timestamp: DateTime.now(),
        status: 'sent',
      );

      if (widget.isInternetChat) {
        // Send via Firestore
        await FirebaseService().sendFirestoreMessage(_chatId, msg);
      } else {
        // Send via P2P
        String payload = jsonEncode({"type": "message", "text": text});
        _p2pService.sendMessage(widget.peerId, payload);
      }

      // Local save and state update
      ref.read(chatProvider(widget.peerId).notifier).sendMessage(msg);
      _msgController.clear();
      _onTypingChanged(''); // Reset typing
    }
  }

  @override
  void dispose() {
    _messagesSubscription?.cancel();
    _typingSubscription?.cancel();
    if (!widget.isInternetChat) {
      _p2pService.stopAll();
    }
    super.dispose();
  }
  
  String _formatTime(DateTime time) {
    int hour = time.hour > 12 ? time.hour - 12 : (time.hour == 0 ? 12 : time.hour);
    String ampm = time.hour >= 12 ? "PM" : "AM";
    String minute = time.minute.toString().padLeft(2, '0');
    return "$hour:$minute $ampm";
  }

  @override
  Widget build(BuildContext context) {
    final messages = ref.watch(chatProvider(widget.peerId));
    final contacts = ref.watch(contactsProvider);

    // Look up the display name from local contacts database.
    final peer = contacts.firstWhere(
      (c) => c.id == widget.peerId,
      orElse: () => ChatUser(id: widget.peerId, name: widget.peerId),
    );
    final displayName = peer.name;

    // Jab naya message aye to AnimatedList me add hone ki animation chalayen.
    if (messages.length > _messagesLength) {
      Future.delayed(Duration.zero, () {
        _listKey.currentState?.insertItem(_messagesLength);
        _messagesLength = messages.length;
      });
    }

    final myUid = FirebaseAuth.instance.currentUser?.uid;

    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FA),
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(70),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 5)),
            ]
          ),
          child: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            leadingWidth: 40,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.black87),
              onPressed: () => Navigator.pop(context),
            ),
            title: Row(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: Colors.grey.shade300,
                  child: const Icon(Icons.person, color: Colors.white),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      displayName.length > 15 ? "${displayName.substring(0, 15)}..." : displayName, 
                      style: const TextStyle(color: Colors.black87, fontSize: 16, fontWeight: FontWeight.bold)
                    ),
                    Row(
                      children: [
                        Container(width: 6, height: 6, decoration: const BoxDecoration(color: Colors.green, shape: BoxShape.circle)), 
                        const SizedBox(width: 4),
                        Text(
                          _isPeerTyping 
                              ? "Typing..." 
                              : (widget.isInternetChat ? "Online" : "Online (P2P)"), 
                          style: TextStyle(
                            color: Colors.green, 
                            fontSize: 12, 
                            fontStyle: _isPeerTyping ? FontStyle.italic : FontStyle.normal
                          ),
                        ),
                      ],
                    )
                  ],
                )
              ],
            ),
            actions: [
              IconButton(icon: const Icon(Icons.videocam_outlined, color: Colors.black87), onPressed: () {}),
              IconButton(icon: const Icon(Icons.phone_outlined, color: Colors.black87), onPressed: () {}),
              const SizedBox(width: 8),
            ],
          ),
        ),
      ),
      body: Column(
        children: [
          // AnimatedList jisme messages smooth slide/fade ho kar aayenge.
          Expanded(
            child: AnimatedList(
              key: _listKey,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
              initialItemCount: messages.length,
              itemBuilder: (context, index, animation) {
                if (index >= messages.length) return const SizedBox.shrink();
                final msg = messages[index];
                bool isMe = msg.senderId == 'me' || msg.senderId == myUid;
                
                return SizeTransition(
                  sizeFactor: animation,
                  child: FadeTransition(
                    opacity: animation,
                    child: Align(
                      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 16),
                        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
                        child: Column(
                          crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: isMe ? const Color(0xFF006A4E) : const Color(0xFFE8F0FE),
                                borderRadius: BorderRadius.only(
                                  topLeft: const Radius.circular(20),
                                  topRight: const Radius.circular(20),
                                  bottomLeft: isMe ? const Radius.circular(20) : const Radius.circular(4),
                                  bottomRight: isMe ? const Radius.circular(4) : const Radius.circular(20),
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    msg.text,
                                    style: TextStyle(
                                      color: isMe ? Colors.white : Colors.black87,
                                      fontSize: 15,
                                      height: 1.4,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(_formatTime(msg.timestamp), style: const TextStyle(color: Colors.grey, fontSize: 11, fontWeight: FontWeight.bold)),
                                if (isMe) ...[
                                  const SizedBox(width: 4),
                                  Icon(
                                    msg.status == 'sent' ? Icons.done : Icons.done_all, 
                                    color: Colors.green, 
                                    size: 14
                                  ),
                                ]
                              ],
                            )
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: const BoxDecoration(color: Color(0xFFF7F8FA)),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: Colors.grey.shade400)),
                  child: Icon(Icons.add, color: Colors.grey.shade700, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: Colors.grey.shade200),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _msgController,
                            onChanged: _onTypingChanged,
                            decoration: const InputDecoration(
                              hintText: "Message...",
                              hintStyle: TextStyle(color: Colors.grey),
                              border: InputBorder.none,
                            ),
                          ),
                        ),
                        Icon(Icons.emoji_emotions_outlined, color: Colors.grey.shade600),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                GestureDetector(
                  onTap: _sendMessage,
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: const BoxDecoration(color: Color(0xFF006A4E), shape: BoxShape.circle),
                    child: const Icon(Icons.send, color: Colors.white, size: 20),
                  ),
                )
              ],
            ),
          )
        ],
      ),
    );
  }
}
