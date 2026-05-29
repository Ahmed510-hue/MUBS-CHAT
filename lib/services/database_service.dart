import 'package:flutter/foundation.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:path/path.dart';
import '../models/user_model.dart';
import '../models/conversation_model.dart';
import '../models/message_model.dart';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  static Database? _database;

  factory DatabaseService() => _instance;
  DatabaseService._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    // Use FFI for desktop platforms
    if (!kIsWeb &&
        (defaultTargetPlatform == TargetPlatform.windows ||
            defaultTargetPlatform == TargetPlatform.linux ||
            defaultTargetPlatform == TargetPlatform.macOS)) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }

    final databasesPath = await getDatabasesPath();
    final path = join(databasesPath, 'mubs_chat.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
      onConfigure: (db) async {
        // Enable foreign key constraints
        await db.execute('PRAGMA foreign_keys = ON');
      },
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE users(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        email TEXT UNIQUE NOT NULL,
        profilePicture TEXT,
        bio TEXT,
        createdAt TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE conversations(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        conversationName TEXT NOT NULL,
        lastMessage TEXT,
        lastMessageTime TEXT,
        participantCount INTEGER NOT NULL DEFAULT 0,
        createdAt TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE messages(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        conversationId INTEGER NOT NULL,
        senderId INTEGER NOT NULL,
        senderName TEXT NOT NULL,
        messageText TEXT NOT NULL,
        sentAt TEXT NOT NULL,
        isRead INTEGER NOT NULL DEFAULT 0,
        mediaUrl TEXT,
        messageType TEXT NOT NULL DEFAULT 'text',
        FOREIGN KEY(conversationId) REFERENCES conversations(id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE conversationParticipants(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        conversationId INTEGER NOT NULL,
        userId INTEGER NOT NULL,
        joinedAt TEXT NOT NULL,
        UNIQUE(conversationId, userId),
        FOREIGN KEY(conversationId) REFERENCES conversations(id) ON DELETE CASCADE,
        FOREIGN KEY(userId) REFERENCES users(id) ON DELETE CASCADE
      )
    ''');
  }

  // ===== USER OPERATIONS =====

  Future<int> insertUser(User user) async {
    final db = await database;
    return await db.insert('users', user.toJson(),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<User?> getUserById(int id) async {
    final db = await database;
    final result = await db.query('users', where: 'id = ?', whereArgs: [id]);
    return result.isEmpty ? null : User.fromJson(result.first);
  }

  Future<User?> getUserByEmail(String email) async {
    final db = await database;
    final result =
        await db.query('users', where: 'email = ?', whereArgs: [email]);
    return result.isEmpty ? null : User.fromJson(result.first);
  }

  Future<List<User>> getAllUsers() async {
    final db = await database;
    final result = await db.query('users', orderBy: 'name ASC');
    return result.map((json) => User.fromJson(json)).toList();
  }

  Future<int> updateUser(User user) async {
    final db = await database;
    return await db.update('users', user.toJson(),
        where: 'id = ?', whereArgs: [user.id]);
  }

  Future<int> deleteUser(int id) async {
    final db = await database;
    return await db.delete('users', where: 'id = ?', whereArgs: [id]);
  }

  // ===== CONVERSATION OPERATIONS =====

  Future<int> insertConversation(Conversation conversation) async {
    final db = await database;
    return await db.insert('conversations', conversation.toJson());
  }

  Future<Conversation?> getConversationById(int id) async {
    final db = await database;
    final result =
        await db.query('conversations', where: 'id = ?', whereArgs: [id]);
    return result.isEmpty ? null : Conversation.fromJson(result.first);
  }

  Future<List<Conversation>> getAllConversations() async {
    final db = await database;
    final result = await db.query('conversations',
        orderBy: 'COALESCE(lastMessageTime, createdAt) DESC');
    return result.map((json) => Conversation.fromJson(json)).toList();
  }

  Future<int> updateConversation(Conversation conversation) async {
    final db = await database;
    return await db.update('conversations', conversation.toJson(),
        where: 'id = ?', whereArgs: [conversation.id]);
  }

  Future<int> deleteConversation(int id) async {
    final db = await database;
    return await db.delete('conversations', where: 'id = ?', whereArgs: [id]);
  }

  // ===== MESSAGE OPERATIONS =====

  Future<int> insertMessage(Message message) async {
    final db = await database;
    final msgId = await db.insert('messages', message.toJson());

    // Update conversation's lastMessage and lastMessageTime
    await db.update(
      'conversations',
      {
        'lastMessage': message.messageText,
        'lastMessageTime': message.sentAt.toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [message.conversationId],
    );

    return msgId;
  }

  Future<Message?> getMessageById(int id) async {
    final db = await database;
    final result =
        await db.query('messages', where: 'id = ?', whereArgs: [id]);
    return result.isEmpty ? null : Message.fromJson(result.first);
  }

  Future<List<Message>> getMessagesByConversation(int conversationId) async {
    final db = await database;
    final result = await db.query('messages',
        where: 'conversationId = ?',
        whereArgs: [conversationId],
        orderBy: 'sentAt ASC');
    return result.map((json) => Message.fromJson(json)).toList();
  }

  Future<List<Message>> getRecentMessages(int conversationId,
      {int limit = 25}) async {
    final db = await database;
    final result = await db.query('messages',
        where: 'conversationId = ?',
        whereArgs: [conversationId],
        orderBy: 'sentAt DESC',
        limit: limit);
    return result.map((json) => Message.fromJson(json)).toList().reversed.toList();
  }

  Future<int> updateMessage(Message message) async {
    final db = await database;
    return await db.update('messages', message.toJson(),
        where: 'id = ?', whereArgs: [message.id]);
  }

  Future<int> deleteMessage(int id) async {
    final db = await database;
    return await db.delete('messages', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> markMessagesAsRead(int conversationId) async {
    final db = await database;
    return await db.update(
      'messages',
      {'isRead': 1},
      where: 'conversationId = ? AND isRead = 0',
      whereArgs: [conversationId],
    );
  }

  Future<int> getUnreadCount(int conversationId) async {
    final db = await database;
    final result = await db.rawQuery(
      'SELECT COUNT(*) as count FROM messages WHERE conversationId = ? AND isRead = 0',
      [conversationId],
    );
    return result.first['count'] as int;
  }

  // ===== PARTICIPANT OPERATIONS =====

  Future<int> addParticipantToConversation(
      int conversationId, int userId) async {
    final db = await database;
    final id = await db.insert(
      'conversationParticipants',
      {
        'conversationId': conversationId,
        'userId': userId,
        'joinedAt': DateTime.now().toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );

    // Update participant count
    await db.rawUpdate('''
      UPDATE conversations
      SET participantCount = (
        SELECT COUNT(*) FROM conversationParticipants WHERE conversationId = ?
      )
      WHERE id = ?
    ''', [conversationId, conversationId]);

    return id;
  }

  Future<List<User>> getConversationParticipants(int conversationId) async {
    final db = await database;
    final result = await db.rawQuery('''
      SELECT u.* FROM users u
      INNER JOIN conversationParticipants cp ON u.id = cp.userId
      WHERE cp.conversationId = ?
    ''', [conversationId]);
    return result.map((json) => User.fromJson(json)).toList();
  }

  Future<int> removeParticipantFromConversation(
      int conversationId, int userId) async {
    final db = await database;
    final count = await db.delete(
      'conversationParticipants',
      where: 'conversationId = ? AND userId = ?',
      whereArgs: [conversationId, userId],
    );

    await db.rawUpdate('''
      UPDATE conversations
      SET participantCount = (
        SELECT COUNT(*) FROM conversationParticipants WHERE conversationId = ?
      )
      WHERE id = ?
    ''', [conversationId, conversationId]);

    return count;
  }

  // ===== UTILITY =====

  Future<void> clearAllData() async {
    final db = await database;
    await db.delete('messages');
    await db.delete('conversationParticipants');
    await db.delete('conversations');
    await db.delete('users');
  }

  Future<void> closeDatabase() async {
    if (_database != null) {
      await _database!.close();
      _database = null;
    }
  }
}
