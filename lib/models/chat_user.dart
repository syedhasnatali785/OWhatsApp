// ChatUser class bnayi gayi hai taake hum user ka data (id, name, profilePic) store kar sakein.
// Alternative: Isko Map<String, dynamic> mein bhi handle kar sakte the, magar strongly typed class errors se bachati hai.
class ChatUser {
  final String id;
  final String name;
  final String? profilePicUrl;
  final String? phoneNumber;
  final String? email;

  ChatUser({
    required this.id,
    required this.name,
    this.profilePicUrl,
    this.phoneNumber,
    this.email,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'profilePicUrl': profilePicUrl,
      'phoneNumber': phoneNumber,
      'email': email,
    };
  }

  factory ChatUser.fromMap(Map<String, dynamic> map) {
    return ChatUser(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      profilePicUrl: map['profilePicUrl'],
      phoneNumber: map['phoneNumber'],
      email: map['email'],
    );
  }
}
