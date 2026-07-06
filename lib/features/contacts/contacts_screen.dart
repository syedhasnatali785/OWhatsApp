import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nearby_connections/nearby_connections.dart';
import '../../providers/contacts_provider.dart';
import '../../providers/firebase_provider.dart';
import '../../core/network/p2p_service.dart';
import '../../core/network/firebase_service.dart';
import '../../core/database/database_service.dart';
import '../../models/chat_user.dart';

// ContactsScreen: local WiFi (P2P), Registered Contacts, aur global directory online status show krta hai.
class ContactsScreen extends ConsumerStatefulWidget {
  const ContactsScreen({super.key});

  @override
  ConsumerState<ContactsScreen> createState() => _ContactsScreenState();
}

class _ContactsScreenState extends ConsumerState<ContactsScreen> {
  final P2PService _p2pService = P2PService();
  final List<String> _wifiDevices = []; // WiFi nearby peers

  // Mock address book / contacts on device
  final List<Map<String, String>> _mockAddressBook = [
    {'name': 'Ali Raza', 'phone': '+923001234567'},
    {'name': 'Zainab Bibi', 'phone': '+923007654321'},
    {'name': 'Osama Malik', 'phone': '+923331112222'},
    {'name': 'Hamza Ahmed', 'phone': '+923214445555'},
    {'name': 'Test Dev', 'phone': '+923000000000'},
  ];

  List<ChatUser> _registeredContacts = [];
  bool _isLoadingMatched = true;

  @override
  void initState() {
    super.initState();
    _startWifiScan();
    _matchContacts();
  }

  // Aas-paas k WiFi devices search karna
  Future<void> _startWifiScan() async {
    await _p2pService.requestPermissions();
    _p2pService.startDiscovery(
      (id, name, serviceId) {
        if (!_wifiDevices.contains(id)) {
          setState(() => _wifiDevices.add(id));
        }
      },
      (id) {
        setState(() => _wifiDevices.remove(id));
      },
    );
  }

  // Device contacts ko Firestore user database se match karna (WhatsApp style contact detection)
  Future<void> _matchContacts() async {
    final phoneNumbers = _mockAddressBook.map((c) => c['phone']!).toList();
    try {
      final matched = await FirebaseService().getMatchedContacts(phoneNumbers);
      
      // Har matched user ko local SQLite DB me save karlo takay names mapping automatically ho jaye
      for (var user in matched) {
        await DatabaseService.instance.insertUser(user);
        ref.read(contactsProvider.notifier).addContact(user);
      }

      if (mounted) {
        setState(() {
          _registeredContacts = matched;
          _isLoadingMatched = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoadingMatched = false);
      }
    }
  }

  @override
  void dispose() {
    _p2pService.stopAll();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final firebaseContactsAsync = ref.watch(firebaseContactsProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF006A4E)),
          onPressed: () => context.pop(),
        ),
        title: const Text(
          "Select Contact",
          style: TextStyle(
            color: Color(0xFF006A4E),
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        children: [
          // --- Section 1: Local Wi-Fi (P2P Auto-Discovery) ---
          Row(
            children: [
              const Icon(Icons.wifi, color: Colors.blue, size: 18),
              const SizedBox(width: 8),
              Text(
                "AVAILABLE ON LOCAL WI-FI (${_wifiDevices.length})",
                style: const TextStyle(
                  color: Colors.grey,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (_wifiDevices.isEmpty)
            const Padding(
              padding: EdgeInsets.only(bottom: 24, left: 26),
              child: Text(
                "Scanning for nearby offline devices...",
                style: TextStyle(color: Colors.grey, fontStyle: FontStyle.italic, fontSize: 13),
              ),
            ),
          ..._wifiDevices.map(
            (id) => Container(
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(12),
              ),
              child: ListTile(
                leading: const CircleAvatar(
                  backgroundColor: Colors.blue,
                  child: Icon(Icons.wifi_tethering, color: Colors.white),
                ),
                title: Text(
                  id,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: const Text("Connect via WiFi (No internet)"),
                onTap: () {
                  _p2pService.requestConnection(
                    id,
                    (peerId, info) => _p2pService.acceptConnection(peerId, (i, p) {}),
                    (peerId, status) {
                      if (status == Status.CONNECTED) {
                        context.push('/chat/$peerId?type=p2p');
                      }
                    },
                    (peerId) {},
                  );
                },
              ),
            ),
          ),

          const SizedBox(height: 16),

          // --- Section 2: Matched Contacts (Registered on OWhatsApp) ---
          Row(
            children: [
              const Icon(Icons.contact_phone, color: Color(0xFF006A4E), size: 18),
              const SizedBox(width: 8),
              const Text(
                "REGISTERED CONTACTS (MATCHED)",
                style: TextStyle(
                  color: Colors.grey,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (_isLoadingMatched)
            const Center(child: Padding(
              padding: EdgeInsets.all(16.0),
              child: CircularProgressIndicator(color: Color(0xFF006A4E)),
            ))
          else if (_registeredContacts.isEmpty)
            const Padding(
              padding: EdgeInsets.only(bottom: 24, left: 26),
              child: Text(
                "No registered contacts found from your address book.",
                style: TextStyle(color: Colors.grey, fontSize: 13),
              ),
            )
          else
            Column(
              children: _registeredContacts.map((user) => ListTile(
                contentPadding: EdgeInsets.zero,
                leading: CircleAvatar(
                  backgroundColor: const Color(0xFF006A4E).withOpacity(0.1),
                  child: Text(user.name[0], style: const TextStyle(color: Color(0xFF006A4E), fontWeight: FontWeight.bold)),
                ),
                title: Text(user.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text(user.phoneNumber ?? "No Phone"),
                trailing: const Icon(Icons.chat_bubble_outline, color: Color(0xFF006A4E)),
                onTap: () {
                  context.push('/chat/${user.id}?type=internet');
                },
              )).toList(),
            ),

          const SizedBox(height: 16),

          // --- Section 3: Global Directory / Online users (Fallback) ---
          Row(
            children: [
              const Icon(Icons.cloud, color: Colors.orange, size: 18),
              const SizedBox(width: 8),
              const Text(
                "GLOBAL USER DIRECTORY",
                style: TextStyle(
                  color: Colors.grey,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          firebaseContactsAsync.when(
            data: (fbContacts) {
              if (fbContacts.isEmpty) {
                return const Padding(
                  padding: EdgeInsets.only(left: 26),
                  child: Text("No users in the global directory yet.", style: TextStyle(color: Colors.grey, fontSize: 13)),
                );
              }
              return Column(
                children: fbContacts.map((c) => ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const CircleAvatar(
                    backgroundColor: Colors.orangeAccent,
                    child: Icon(Icons.cloud, color: Colors.white),
                  ),
                  title: Text(c.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(c.email ?? "No Email"),
                  trailing: const Icon(Icons.chat_bubble_outline, color: Color(0xFF006A4E)),
                  onTap: () {
                    // Start internet chat
                    context.push('/chat/${c.id}?type=internet');
                  },
                )).toList(),
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (err, stack) => Text("Error: $err", style: const TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
