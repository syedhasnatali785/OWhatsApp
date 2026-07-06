// Flutter material design tools import kar rahe hain.
import 'package:flutter/material.dart';
// Typed data bytes (Uint8List) ko manage karne k liye.
import 'dart:typed_data';
// String decoding (utf8) k liye.
import 'dart:convert';
// P2P service jo humne banayi thi usko import kara.
import '../../core/network/p2p_service.dart';
// Nearby connections k objects (Payload) k liye package zaroori hai.
import 'package:nearby_connections/nearby_connections.dart';

// Ye screen stateful hogi kyu k devices dhundne pe screen update karni paregi.
// Alternative: Riverpod StateNotifier use karsakte thy but UI demo k liye StatefulWidget simple hai aur asani se samajh aata hai.
class P2PScreen extends StatefulWidget {
  const P2PScreen({super.key});

  @override
  State<P2PScreen> createState() => _P2PScreenState();
}

class _P2PScreenState extends State<P2PScreen> {
  // P2PService ka object bana rahe hain takay functions (advertise/discover) call kar sakein.
  final P2PService _p2pService = P2PService();
  
  // List jis me dhundhe gaye dosto (peers) k naam/ids aayengi. Ye UI pe dikhani hongi.
  final List<String> _foundEndpoints = [];
  
  // List jo connected dosto ki ids rakhegi, jinhe message bheja ja sakta hai.
  final List<String> _connectedEndpoints = [];
  
  // Messages ki list UI pe (chat screen me) dikhane k liye.
  final List<String> _messages = [];
  
  // Text input box se message padhne k liye controller banaya hai.
  final TextEditingController _msgController = TextEditingController();

  // Jab screen open hoti hai to permissions mangte hain (Android location waghera).
  @override
  void initState() {
    super.initState();
    _p2pService.requestPermissions();
  }

  // Advertising shuru karne ka function (apne ap ko host banane k liye ta k log connect hon).
  void _startAdvertising() {
    _p2pService.startAdvertising(
      (endpointId, connectionInfo) {
        // Jab koi request bhejta hai to hum idhar hi automatic accept karlete hain.
        _p2pService.acceptConnection(endpointId, _onPayloadReceived);
      },
      (endpointId, status) {
        // Connection successfully ban jane par list me add aur setState se screen update.
        if (status == Status.CONNECTED) {
          setState(() {
            _connectedEndpoints.add(endpointId);
          });
        }
      },
      (endpointId) {
        // Connection tootne par list se nikal dena aur screen update karna zaroori hai.
        setState(() {
          _connectedEndpoints.remove(endpointId);
        });
      },
    );
  }

  // Dhundna shuru karne ka function (client banne k liye).
  void _startDiscovery() {
    _p2pService.startDiscovery(
      (endpointId, endpointName, serviceId) {
        // Koi naya device milne par check karte hain k pehle se list me na ho, phir screen update.
        if (!_foundEndpoints.contains(endpointId)) {
          setState(() {
            _foundEndpoints.add(endpointId);
          });
        }
      },
      (endpointId) {
        // Koi device range se bahar jaye to list se nikal kar ui theek kardo.
        setState(() {
          _foundEndpoints.remove(endpointId);
        });
      },
    );
  }

  // Jab dost (peer) ki taraf se data (Message/File) aye to ye function call hoga.
  void _onPayloadReceived(String endpointId, Payload payload) {
    // Check karte hain k ye data sirf Text message (BYTES type) hai.
    if (payload.type == PayloadType.BYTES) {
      // Bytes (Uint8List) ko wapas String (text) me badalna utf8.decode() ki madad se.
      String message = utf8.decode(payload.bytes!);
      setState(() {
        // Chat list me naya message lagana taake user ko dikhe.
        _messages.add("Dost: $message");
      });
    }
  }

  // Apna likha hua message bhejne ka function.
  void _sendMessage() {
    String text = _msgController.text; // Textbox se text uthaya.
    // Ensure karte hain k text khali na ho aur koi banda connected zaroor ho.
    if (text.isNotEmpty && _connectedEndpoints.isNotEmpty) {
      // Sab connected dosto ko loop chala k ye message bhej dia.
      // Alternative: Group chat ki bajaye sirf 1 selected bnde ko bhejte magar abhi sabko bhej rahe.
      for (String id in _connectedEndpoints) {
        _p2pService.sendMessage(id, text);
      }
      setState(() {
        // Screen pe apna message bhi dikhana laazmi hai.
        _messages.add("Mai: $text");
      });
      // Bhejne k baad textbox khali kar dena taake agla message likha jasake.
      _msgController.clear();
    }
  }

  // Jab ye screen band (back) hogi to sab connections aur controllers free (dispose) kar dene chahye battery bachane k liye.
  @override
  void dispose() {
    _p2pService.stopAll();
    _msgController.dispose();
    super.dispose();
  }

  // Ye actual Screen ka UI widget tree hai.
  @override
  Widget build(BuildContext context) {
    // Scaffold basic parda (layout) deta hai.
    return Scaffold(
      appBar: AppBar(title: const Text("Offline P2P Chat")),
      // Column cheezon ko uper se niche (vertically) lagata hai.
      body: Column(
        children: [
          // Buttons (Advertise aur Discover) barabar dikhane k liye Row me dale hain.
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly, // Dono side se barabar gap dega.
            children: [
              ElevatedButton(
                onPressed: _startAdvertising, // Advertise Button click pe call.
                child: const Text("Mujhe Dhundo"), // "Mujhe Dhundo" ka matlab aap host ban rahe ho.
              ),
              ElevatedButton(
                onPressed: _startDiscovery, // Discovery Button click pe call.
                child: const Text("Dost Dhundo"), // "Dost Dhundo" se aap as a client dusron ko dhundenge.
              ),
            ],
          ),
          const Divider(), // Ek patli si line separating bar.
          const Text("Milay Hue Dost (Tap to Connect):"),
          // List view jo doston ko dikhayegi. Height 100 limit ki hai taake saari screen na le le.
          SizedBox(
            height: 100,
            // ListView.builder list ko optimize banata hai (lazy loading), jo screen pe dikh raha ho sirf usay render karta hai.
            child: ListView.builder(
              itemCount: _foundEndpoints.length, // Kitne dost dhundh liye.
              itemBuilder: (context, index) {
                String peerId = _foundEndpoints[index];
                // ListTile aik bani banayi khoobsorat row hai item k liye.
                return ListTile(
                  title: Text(peerId), // Peer ka nam.
                  onTap: () {
                    // Dost k naam pe tap karne se usko connection ki dawat (request) bhejenge.
                    _p2pService.requestConnection(
                      peerId,
                      (id, connectionInfo) {
                        // Request bhej kar receiver side ka logic. Accept karenge to judh jayenge.
                        _p2pService.acceptConnection(id, _onPayloadReceived);
                      },
                      (id, status) {
                        // Connection success hone pe _connected list me update kar k ui ko btana.
                        if (status == Status.CONNECTED) {
                          setState(() => _connectedEndpoints.add(id));
                        }
                      },
                      (id) {
                        // Disconnect hone pe is list se hta dia.
                        setState(() => _connectedEndpoints.remove(id));
                      },
                    );
                  },
                );
              },
            ),
          ),
          const Divider(), // Ek aur separating line.
          // Baki saari bachi hui jaga me chat messages dikhana k liye Expanded widget lagaya.
          Expanded(
            child: ListView.builder(
              itemCount: _messages.length, // Chat messages ki kul tadaad.
              itemBuilder: (context, index) {
                // Har message ko list item bana kar dikhana.
                return ListTile(
                  title: Text(_messages[index]), // Message text print ho jaye.
                );
              },
            ),
          ),
          // Niche Text box aur send button bnane ka area.
          Padding(
            padding: const EdgeInsets.all(8.0), // Charon konon se 8 pixel ka gap taake thora khula khula dikhe.
            child: Row(
              children: [
                // TextField (dabbe) ko full width lene k liye Expanded dia.
                Expanded(
                  child: TextField(
                    controller: _msgController, // text enter karne/padhne k liye controller chahiye hota hai.
                    decoration: const InputDecoration(hintText: "Message likhein..."), // dabbe ke andar background text.
                  ),
                ),
                // Bhejne (Send) ka button, Icon k sath.
                IconButton(
                  icon: const Icon(Icons.send),
                  onPressed: _sendMessage, // Button dabaney par message _sendMessage() function me jayega.
                )
              ],
            ),
          )
        ],
      ),
    );
  }
}
