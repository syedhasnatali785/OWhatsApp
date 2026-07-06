// ChatMessage class har ek message ka data hold karti hai (kisne bheja, kisko bheja, kya text hai).
// Alternative: Direct Map use karna, but strongly typed class maintain karna asaan hai.
class ChatMessage {
  final String id; // Message ki unique ID
  final String senderId; // Bhejne wale ki ID
  final String receiverId; // Receive karne wale ki ID
  final String text; // Message ka actual text
  final DateTime timestamp; // Message ka time
  final String status; // Message ka status: pending, sent, delivered, read

  // Constructor sab required fields mangta hai.
  ChatMessage({
    required this.id,
    required this.senderId,
    required this.receiverId,
    required this.text,
    required this.timestamp,
    required this.status,
  });

  // SQLite me store karne ke liye object ko Map me convert karte hain.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'senderId': senderId,
      'receiverId': receiverId,
      'text': text,
      'timestamp': timestamp.millisecondsSinceEpoch, // DateTime ko integer(milliseconds) me save kar rahe hain kyunki SQLite me DateTime type nahi hoti.
      'status': status,
    };
  }

  // Map ko wapas ChatMessage object me parse karne ke liye.
  factory ChatMessage.fromMap(Map<String, dynamic> map) {
    return ChatMessage(
      id: map['id'] ?? '',
      senderId: map['senderId'] ?? '',
      receiverId: map['receiverId'] ?? '',
      text: map['text'] ?? '',
      // Integer (milliseconds) ko dobara DateTime object me convert kar rahe hain.
      timestamp: DateTime.fromMillisecondsSinceEpoch(map['timestamp'] ?? 0),
      status: map['status'] ?? 'pending',
    );
  }
}
