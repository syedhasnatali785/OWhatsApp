// Flutter packages import kar rahe hain.
import 'package:flutter/material.dart';
import '../../core/network/p2p_service.dart';
import 'package:nearby_connections/nearby_connections.dart';
import 'package:go_router/go_router.dart';

// Ye screen "Pair via Wi-Fi" dikhayegi jisme mockup k mutabiq radar animation hogi.
// Alternative: Simple text list bhi ban sakti thi magar UI acha karne k liye custom animations use kin.
class PairingScreen extends StatefulWidget {
  const PairingScreen({super.key});

  @override
  State<PairingScreen> createState() => _PairingScreenState();
}

// SingleTickerProviderStateMixin zaroori hai jab screen pe koi cheez musalsal animate (harkat) kar rahi ho.
class _PairingScreenState extends State<PairingScreen> with SingleTickerProviderStateMixin {
  // Animation ko control karne k liye controller.
  late AnimationController _radarController;
  // P2P network wali class ka object.
  final P2PService _p2pService = P2PService();
  // Jo dost milenge unki IDs yahan save hongi.
  final List<String> _foundDevices = [];

  @override
  void initState() {
    super.initState();
    // Animation 2 second ki banayi jo bar bar repeat hogi (Radar k phelne ka effect).
    _radarController = AnimationController(vsync: this, duration: const Duration(seconds: 2))..repeat();
    
    // Yahan hum pehle permissions lenge aur phir discovery start kar denge.
    _initPairing();
  }

  // Permissions lena aur dhundna shuru karna.
  Future<void> _initPairing() async {
    await _p2pService.requestPermissions();
    _startDiscovery();
    // Note: Demo k liye sath advertise bhi kar rahe takay dusra banda bhi hume dekh sake.
    _startAdvertising();
  }

  // Dusre dosto ko dhundne ka logic (Same as purani p2p screen magar ab background pe).
  void _startDiscovery() {
    _p2pService.startDiscovery((id, name, serviceId) {
      // Agar naya device mila to list me add aur UI update.
      if (!_foundDevices.contains(id)) {
        setState(() => _foundDevices.add(id));
      }
    }, (id) {
      // Agar wo gayab ho gaya to nikal do.
      setState(() => _foundDevices.remove(id));
    });
  }

  // Dusron ko apna ap dikhana takay wo connect ho sakein.
  void _startAdvertising() {
    _p2pService.startAdvertising(
      (id, info) {
        // Koi request bhejega to foran accept karlenge. (Data lene ka func dummy diya ha q k asal chat page pe hoga).
        _p2pService.acceptConnection(id, (id, payload) {}); 
      },
      (id, status) {
        // Agar succesfully jud gaye dono.
        if (status == Status.CONNECTED) {
          // Connect hone k baad user ko real Chat page pe bhej do id k sath.
          context.push('/chat/$id');
        }
      },
      (id) {}, // Disconnect logic abi skip ki hai.
    );
  }

  @override
  void dispose() {
    // Screen band hone pe animation rokna bohat zaroori hai warna app crash hogi.
    _radarController.dispose();
    _p2pService.stopAll();
    super.dispose();
  }

  // Asal UI jo mobile pe dikhegi.
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA), // Halki safed (off-white) background.
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0, // Shadow hataya.
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.black87),
          onPressed: () => context.pop(), // Wapis pichli screen pe jane k liye Back/Close button.
        ),
        title: const Text("Pair via Wi-Fi", style: TextStyle(color: Colors.black87)),
        centerTitle: true,
      ),
      body: ListView(
        children: [
          const SizedBox(height: 40),
          // Radar Animation Center pe.
          Center(
            // AnimatedBuilder isliye takay sirf itna sa hissa update ho pori screen na ho.
            child: AnimatedBuilder(
              animation: _radarController,
              builder: (context, child) {
                // Stack ek ke upar ek cheezain rakhne k liye.
                return Stack(
                  alignment: Alignment.center,
                  children: [
                    // Pehla phelta hua circle (transparent green).
                    Container(
                      width: 150 + (_radarController.value * 100), // Size waqt k sath (0 se 100) barh raha.
                      height: 150 + (_radarController.value * 100),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.green.withOpacity(1.0 - _radarController.value), // Fade out (gayab) ho raha hai.
                      ),
                    ),
                    // Darmiyan wala thos (solid) circle aur icon.
                    Container(
                      width: 120,
                      height: 120,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.green.shade200,
                      ),
                      child: const Icon(Icons.wifi_tethering, size: 50, color: Color(0xFF006A4E)),
                    ),
                  ],
                );
              },
            ),
          ),
          const SizedBox(height: 30),
          const Text("Scanning for devices...", style: TextStyle(color: Color(0xFF006A4E), fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          const Text("Make sure the other device is on the\nsame network and in pairing mode.", textAlign: TextAlign.center, style: TextStyle(color: Colors.grey)),
          const SizedBox(height: 30),
          
          // Info wala neela dabba mockup ki tarah (jahan info icon aur text hota hai).
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.blue.shade100),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start, // Top se align kara.
                children: [
                  Icon(Icons.info_outline, color: Colors.green.shade400),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      "OWhatsApp uses your local Wi-Fi network for a secure, peer-to-peer connection. This process does not require an active internet connection or cellular data.",
                      style: TextStyle(color: Colors.black87, height: 1.4),
                    ),
                  )
                ],
              ),
            ),
          ),
          
          const SizedBox(height: 30),
          // Available devices ki choti heading.
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text("AVAILABLE DEVICES", style: TextStyle(color: Colors.grey, letterSpacing: 1.2, fontWeight: FontWeight.bold, fontSize: 12)),
                Icon(Icons.circle, size: 10, color: Colors.green), // Chota hara nuqta jo active state dikhata hai.
              ],
            ),
          ),
          
          const SizedBox(height: 10),
          // Doston ki (Devices) list jo dhundi gayi.
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: _foundDevices.length,
              itemBuilder: (context, index) {
                String peerId = _foundDevices[index];
                // Ek device k liye card (dabba).
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade50,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: ListTile(
                    // Mobile wala icon circle k andar.
                    leading: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.phone_iphone, color: Colors.black87),
                    ),
                    title: Text("Device: $peerId", style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: const Text("OWhatsApp peer"),
                    // Connect ka hara button right side pe.
                    trailing: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF006A4E), // Mockup wala Dark green button.
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                      ),
                      onPressed: () {
                        // Connect dabane par p2p connection request.
                        _p2pService.requestConnection(
                          peerId,
                          (id, info) => _p2pService.acceptConnection(id, (id, payload) {}),
                          (id, status) {
                            if (status == Status.CONNECTED) {
                              // Jab properly connect ho jaye to screen change kar do (Chat pe).
                              context.push('/chat/$id'); 
                            }
                          },
                          (id) {},
                        );
                      },
                      child: const Text("Connect", style: TextStyle(color: Colors.white)),
                    ),
                  ),
                );
              },
            ),
          ],
      ),
    );
  }
}
