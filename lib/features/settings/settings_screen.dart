// Flutter material tools import.
import 'package:flutter/material.dart';

// Settings screen jisme profile aur dosre options hongay bilkul mockup jese.
// Alternative: Hum yaha list view k bajaye hardcoded columns bna sakte the, magar ListView better scroll support deti hai.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Scaffold ek nayi screen deta hai.
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA), // Halki si off-white background modern look k liye.
      appBar: AppBar(
        title: const Text('Settings'),
        backgroundColor: Colors.transparent, // Appbar ko piche k background se mila dia.
        elevation: 0, // Appbar ki shadow khatam kardi.
        centerTitle: false, // Title left pe dikhane k liye (iOS style).
        actions: [
          // Search icon appbar k right side pe.
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {}, // Abhi k liye kuch nai karega.
          ),
          // Choti si profile picture bhi right pe.
          const Padding(
            padding: EdgeInsets.only(right: 16.0),
            child: CircleAvatar(
              radius: 14,
              backgroundImage: NetworkImage('https://i.pravatar.cc/150?img=47'), // Dummy image net se.
            ),
          )
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8), // Kinaro se gap dena.
        children: [
          // 1. Profile Section ka dabba (Card).
          _buildProfileCard(context),
          
          const SizedBox(height: 24), // Bich me thori khali jaga.
          const Text("Notifications", style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          
          // 2. Notifications wala dabba.
          _buildSettingsBox([
            _buildTile(Icons.notifications_none, "Message Notifications", trailing: Switch(value: true, onChanged: (v){}, activeColor: Colors.green)),
            _buildTile(Icons.vibration, "Vibrate", trailingText: "Default"),
            _buildTile(Icons.music_note, "Tone", trailingText: "Celestial"),
          ]),

          const SizedBox(height: 24),
          const Text("Data and Storage", style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          
          // 3. Data Storage wala dabba.
          _buildSettingsBox([
            _buildTile(Icons.storage, "Manage Storage\n1.2 GB used of 5 GB", isThreeLine: true, hasArrow: true),
            _buildTile(Icons.network_check, "Network Usage", hasArrow: true),
          ]),

          const SizedBox(height: 24),
          // 4. Security aur Appearance k dabbey aamne samne (Row me).
          Row(
            children: [
              Expanded(child: _buildGridBox(Icons.security, "Security", "Two-step\nverification\nactive")),
              const SizedBox(width: 12), // Dono k bich gap.
              Expanded(child: _buildGridBox(Icons.color_lens_outlined, "Appearance", "System Light\nTheme")),
            ],
          ),

          const SizedBox(height: 24),
          const Text("Help", style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          
          // 5. Help wala dabba.
          _buildSettingsBox([
            _buildTile(Icons.help_outline, "Help Center", trailing: const Icon(Icons.open_in_new, color: Colors.grey)),
            _buildTile(Icons.info_outline, "App Info", trailingText: "v2.4.0"),
          ]),

          const SizedBox(height: 24),
          
          // 6. Log Out Button.
          Container(
            decoration: BoxDecoration(
              border: Border.all(color: Colors.red.shade200), // Laal rang ka border.
              borderRadius: BorderRadius.circular(12), // Kinare gol kiye.
            ),
            child: ListTile(
              title: const Center(child: Text("Log Out", style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold))),
              onTap: () {}, // Log out logic ayegi.
            ),
          ),
          const SizedBox(height: 40), // Niche se extra gap navigation bar k liye.
        ],
      ),
    );
  }

  // Profile Card banane ka alag function ta k code lamba na ho.
  Widget _buildProfileCard(BuildContext context) {
    // Ek khoobsorat dabba jiske kinare gol hain (Radius 16).
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16), // Kinare gol.
        border: Border.all(color: Colors.grey.shade200), // Halka sa border.
      ),
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          // Badi profile pic.
          const CircleAvatar(
            radius: 30,
            backgroundImage: NetworkImage('https://i.pravatar.cc/150?img=47'),
          ),
          const SizedBox(width: 16),
          // Naam aur Handle.
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Alex Thompson", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                Text("@alex_t • Always exploring", style: TextStyle(color: Colors.grey)),
              ],
            ),
          ),
          // Arrow icon.
          const Icon(Icons.chevron_right, color: Colors.grey),
        ],
      ),
    );
  }

  // Settings ki list items ko ek gol dabbe me daalne ka function.
  Widget _buildSettingsBox(List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        children: children, // Isme wo saari line items ayengi jo pass ki gayi thi.
      ),
    );
  }

  // Ek single setting ki line banane ka function (e.g. Vibrate - Default).
  Widget _buildTile(IconData icon, String title, {Widget? trailing, String? trailingText, bool hasArrow = false, bool isThreeLine = false}) {
    // Agar trailing widget nahi dia gya to text ya arrow laga do.
    Widget? finalTrailing = trailing;
    if (finalTrailing == null) {
      if (trailingText != null) {
        finalTrailing = Text(trailingText, style: const TextStyle(color: Colors.grey, fontSize: 14));
      } else if (hasArrow) {
        finalTrailing = const Icon(Icons.chevron_right, color: Colors.grey);
      }
    }

    return ListTile(
      leading: Icon(icon, color: Colors.black87), // Start wala icon.
      title: Text(title), // Main text.
      trailing: finalTrailing, // End wali cheez.
      isThreeLine: isThreeLine, // Agar text bara hai to 3 lines le lay.
    );
  }

  // Security aur Appearance k liye chote dabbe banane ka function.
  Widget _buildGridBox(IconData icon, String title, String subtitle) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Colors.green, size: 28), // Hari rang ka bara icon.
          const SizedBox(height: 12),
          Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(subtitle, style: const TextStyle(color: Colors.grey, fontSize: 13)),
        ],
      ),
    );
  }
}
