// SQLite packages aur models ko import kar rahe hain.
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../../models/chat_message.dart';
import '../../models/chat_user.dart';

// DatabaseService class SQLite data manage karne ke liye banayi hai.
// Alternative: Hive, Isar ya SharedPreferences bhi use ho sakte the, magar relational data (chats) ke liye SQLite best hai.
class DatabaseService {
  // Singleton pattern banaya hai taake pure app me ek hi database instance use ho.
  // Alternative: Dependency injection (Riverpod/GetIt) ke through bhi instance pass kar sakte hain.
  static final DatabaseService instance = DatabaseService._init();
  static Database? _database; // Database object ko cache karne ke liye.

  // Private constructor taake bahar se koi aur instance na bana sake.
  DatabaseService._init();

  // Getter method jo database return karega. Agar pehle se bana hai to wahi dega, warna naya banayega.
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('owhatsapp.db'); // DB file ka naam
    return _database!;
  }

  // DB file path set karta hai aur usko open karta hai.
  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath(); // Android/iOS ki default DB location nikalta hai.
    final path = join(dbPath, filePath); // Path ko properly join karta hai file name ke sath.

    // openDatabase function DB open ya create karta hai.
    return await openDatabase(
      path,
      version: 2, // Upgraded version for schema change
      onCreate: _createDB, // Pehli dafa DB banate waqt tables banata hai.
      onUpgrade: _upgradeDB, // Version upgrade hone pe column add karta hai.
    );
  }

  // Schema upgrade migration logic.
  Future _upgradeDB(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      try {
        await db.execute('ALTER TABLE users ADD COLUMN phoneNumber TEXT');
        await db.execute('ALTER TABLE users ADD COLUMN email TEXT');
      } catch (e) {
        // dynamic column adding catch
      }
    }
  }

  // Tables create karne ka function.
  Future _createDB(Database db, int version) async {
    // users table banane ki query.
    await db.execute('''
      CREATE TABLE users (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        profilePicUrl TEXT,
        phoneNumber TEXT,
        email TEXT
      )
    ''');

    // messages table banane ki query.
    await db.execute('''
      CREATE TABLE messages (
        id TEXT PRIMARY KEY,
        senderId TEXT NOT NULL,
        receiverId TEXT NOT NULL,
        text TEXT NOT NULL,
        timestamp INTEGER NOT NULL,
        status TEXT NOT NULL
      )
    ''');
  }

  // Naya user add ya update karne ka function.
  Future<void> insertUser(ChatUser user) async {
    final db = await instance.database;
    // ConflictAlgorithm.replace ka matlab hai agar user pehle se mojood ho to usay overwrite kardo.
    await db.insert('users', user.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  // Saare users nikalne ka function.
  Future<List<ChatUser>> getUsers() async {
    final db = await instance.database;
    final result = await db.query('users');
    // Map list ko ChatUser object list me map kar rahe hain.
    return result.map((json) => ChatUser.fromMap(json)).toList();
  }

  // Naya message db me dalne ka function.
  Future<void> insertMessage(ChatMessage message) async {
    final db = await instance.database;
    await db.insert('messages', message.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  // Kisi specific receiver ke sath chat history nikalne ka function.
  Future<List<ChatMessage>> getMessages(String receiverId) async {
    final db = await instance.database;
    final result = await db.query(
      'messages',
      where: 'receiverId = ? OR senderId = ?', // condition check karne k liye
      whereArgs: [receiverId, receiverId], // SQL injection se bachne ke liye args alag pas kiye.
      orderBy: 'timestamp ASC' // Puranay messages pehle aayenge (Ascending order).
    );
    return result.map((json) => ChatMessage.fromMap(json)).toList();
  }

  // Recent conversations aur unke aakhri messages get karne ka function.
  Future<List<Map<String, dynamic>>> getRecentChats(String myId) async {
    final db = await instance.database;
    final result = await db.rawQuery('''
      SELECT u.*, 
        (SELECT text FROM messages 
         WHERE (senderId = u.id AND receiverId = ?) 
            OR (senderId = ? AND receiverId = u.id) 
         ORDER BY timestamp DESC LIMIT 1) as lastMessage,
        (SELECT timestamp FROM messages 
         WHERE (senderId = u.id AND receiverId = ?) 
            OR (senderId = ? AND receiverId = u.id) 
         ORDER BY timestamp DESC LIMIT 1) as lastMessageTime
      FROM users u
      WHERE lastMessage IS NOT NULL
      ORDER BY lastMessageTime DESC
    ''', [myId, myId, myId, myId]);
    return result;
  }
}
