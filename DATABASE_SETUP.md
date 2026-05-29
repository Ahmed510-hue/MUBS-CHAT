# SQLite Database Setup Guide for MUBS Chat

## Overview
This guide explains how to use the SQLite database setup in your Flutter chat application. The database is configured to store users, conversations, messages, and conversation participants.

## Files Created

### Models
- **`lib/models/user_model.dart`** - User data model
- **`lib/models/conversation_model.dart`** - Conversation data model  
- **`lib/models/message_model.dart`** - Message data model

### Services
- **`lib/services/database_service.dart`** - Main database service (singleton pattern)
- **`lib/services/database_examples.dart`** - Usage examples

## Database Schema

### Users Table
```sql
CREATE TABLE users(
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  name TEXT NOT NULL,
  email TEXT UNIQUE NOT NULL,
  profilePicture TEXT,
  bio TEXT,
  createdAt TEXT NOT NULL
)
```

### Conversations Table
```sql
CREATE TABLE conversations(
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  conversationName TEXT NOT NULL,
  lastMessage TEXT,
  lastMessageTime TEXT,
  participantCount INTEGER NOT NULL,
  createdAt TEXT NOT NULL
)
```

### Messages Table
```sql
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
  FOREIGN KEY(conversationId) REFERENCES conversations(id)
)
```

### Conversation Participants Table
```sql
CREATE TABLE conversationParticipants(
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  conversationId INTEGER NOT NULL,
  userId INTEGER NOT NULL,
  joinedAt TEXT NOT NULL,
  UNIQUE(conversationId, userId),
  FOREIGN KEY(conversationId) REFERENCES conversations(id),
  FOREIGN KEY(userId) REFERENCES users(id)
)
```

## Quick Start

### 1. Basic Usage
```dart
import 'package:mad/services/database_service.dart';
import 'package:mad/models/user_model.dart';

// Get database instance (singleton)
final db = DatabaseService();

// Create a user
final user = User(
  name: 'John Doe',
  email: 'john@example.com',
  createdAt: DateTime.now(),
);
final userId = await db.insertUser(user);

// Retrieve user
final retrievedUser = await db.getUserById(userId);
print(retrievedUser?.name);
```

### 2. Initializing in main.dart
```dart
import 'package:mad/services/database_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize database (optional - will be created on first use)
  final db = DatabaseService();
  await db.database; // Ensure database is initialized
  
  final prefs = await SharedPreferences.getInstance();
  final savedDark = prefs.getBool('darkMode') ?? false;
  darkModeNotifier.value = savedDark;
  runApp(const MyApp());
}
```

### 3. Using in Widgets/Screens
```dart
import 'package:flutter/material.dart';
import 'package:mad/services/database_service.dart';
import 'package:mad/models/conversation_model.dart';

class ConversationScreen extends StatefulWidget {
  @override
  State<ConversationScreen> createState() => _ConversationScreenState();
}

class _ConversationScreenState extends State<ConversationScreen> {
  final db = DatabaseService();
  late Future<List<Conversation>> _conversations;

  @override
  void initState() {
    super.initState();
    _conversations = db.getAllConversations();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Conversation>>(
      future: _conversations,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Center(child: Text('No conversations'));
        }

        return ListView.builder(
          itemCount: snapshot.data!.length,
          itemBuilder: (context, index) {
            final conversation = snapshot.data![index];
            return ListTile(
              title: Text(conversation.conversationName),
              subtitle: Text(conversation.lastMessage ?? 'No messages'),
            );
          },
        );
      },
    );
  }
}
```

## Available Methods

### User Operations
- `insertUser(User user)` - Add a new user
- `getUserById(int id)` - Get user by ID
- `getUserByEmail(String email)` - Get user by email
- `getAllUsers()` - Get all users
- `updateUser(User user)` - Update user details
- `deleteUser(int id)` - Delete a user

### Conversation Operations
- `insertConversation(Conversation conversation)` - Create new conversation
- `getConversationById(int id)` - Get conversation by ID
- `getAllConversations()` - Get all conversations (sorted by latest message)
- `updateConversation(Conversation conversation)` - Update conversation
- `deleteConversation(int id)` - Delete conversation

### Message Operations
- `insertMessage(Message message)` - Send a new message
- `getMessageById(int id)` - Get message by ID
- `getMessagesByConversation(int conversationId)` - Get all messages in a conversation
- `getRecentMessages(int conversationId, {int limit = 25})` - Get recent messages
- `updateMessage(Message message)` - Update message
- `deleteMessage(int id)` - Delete message
- `markMessagesAsRead(int conversationId)` - Mark all messages as read

### Participant Operations
- `addParticipantToConversation(int conversationId, int userId)` - Add user to conversation
- `getConversationParticipants(int conversationId)` - Get all participants
- `removeParticipantFromConversation(int conversationId, int userId)` - Remove user from conversation

### Utility
- `clearAllData()` - Clear all database data
- `closeDatabase()` - Close database connection

## Tips and Best Practices

### 1. Use Singleton Pattern
The `DatabaseService` uses a singleton pattern, so always get the instance the same way:
```dart
final db = DatabaseService();
```

### 2. Handle Async Operations
All database operations are async. Use `await` or `.then()`:
```dart
// Using await
final user = await db.getUserById(1);

// Or with FutureBuilder in widgets
FutureBuilder(
  future: db.getAllConversations(),
  builder: (context, snapshot) { ... }
)
```

### 3. Error Handling
Wrap database operations in try-catch:
```dart
try {
  final user = await db.getUserById(1);
} catch (e) {
  print('Error: $e');
}
```

### 4. Relationships
- Use `conversationParticipants` table to link users to conversations
- Foreign keys ensure referential integrity
- Always add participants when creating a conversation

### 5. Message Types
Supported message types in the `messageType` field:
- `'text'` - Plain text messages
- `'image'` - Image messages
- `'file'` - File attachments
- `'ai_response'` - AI assistant responses

### 6. Database Location
The database file (`mubs_chat.db`) is stored in the app's documents directory:
- **Android**: `/data/data/com.example.mad/databases/`
- **iOS**: `/Documents/`
- **Windows/Mac/Linux**: Platform-specific app data directory

## Debugging

### View Database in Browser
For web development, you can inspect the database:
```dart
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

// Print database path
final db = DatabaseService();
final dbPath = await getDatabasesPath();
print('Database location: $dbPath');
```

### Clear All Data
To reset the database during development:
```dart
final db = DatabaseService();
await db.clearAllData();
print('Database cleared');
```

## Integration with Existing Code

### With AI Service
```dart
// Save AI responses to database
final message = Message(
  conversationId: conversationId,
  senderId: 0, // System user
  senderName: 'AI Assistant',
  messageText: aiResponse,
  sentAt: DateTime.now(),
  messageType: 'ai_response',
);
await db.insertMessage(message);
```

### With File Picker
```dart
// Save file references
final message = Message(
  conversationId: conversationId,
  senderId: userId,
  senderName: userName,
  messageText: 'Shared a file: ${pickedFile.name}',
  sentAt: DateTime.now(),
  mediaUrl: pickedFile.path,
  messageType: 'file',
);
await db.insertMessage(message);
```

### With Image Picker
```dart
// Save profile pictures and image messages
// For profile picture:
final updatedUser = user.copyWith(
  profilePicture: imagePath,
);
await db.updateUser(updatedUser);

// For image messages:
final message = Message(
  conversationId: conversationId,
  senderId: userId,
  senderName: userName,
  messageText: 'Shared an image',
  sentAt: DateTime.now(),
  mediaUrl: imagePath,
  messageType: 'image',
);
await db.insertMessage(message);
```

## Next Steps

1. **Replace mock data** in chat screens with real database queries
2. **Integrate with AI Service** to save AI responses
3. **Add offline support** - Messages sync when online
4. **Implement search** - Query messages and conversations
5. **Add encryption** - Use `sqflite_cipher` for encrypted database
6. **Add backup** - Implement cloud backup functionality

For more examples, see `lib/services/database_examples.dart`
