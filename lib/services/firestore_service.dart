import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'dart:io';
import 'dart:convert';

class FirestoreService {
  final _db = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

  String? get currentUid => _auth.currentUser?.uid;
  String? get currentName => _auth.currentUser?.displayName;

  // ─── TYPING INDICATOR ────────────────────────────────────────────────────

  /// Call when current user starts/stops typing in a conversation.
  Future<void> setTyping(String conversationId, bool isTyping) async {
    final uid = currentUid;
    if (uid == null) return;
    await _db
        .collection('conversations')
        .doc(conversationId)
        .collection('typing')
        .doc(uid)
        .set({'isTyping': isTyping, 'updatedAt': FieldValue.serverTimestamp()});
  }

  /// Stream that returns true when the OTHER person is typing.
  Stream<bool> getTypingStream(String conversationId) {
    final uid = currentUid;
    return _db
        .collection('conversations')
        .doc(conversationId)
        .collection('typing')
        .snapshots()
        .map((snap) {
      for (final doc in snap.docs) {
        if (doc.id != uid && doc.data()['isTyping'] == true) return true;
      }
      return false;
    });
  }

  // ─── PRESENCE ─────────────────────────────────────────────────────────────

  /// Call when app comes to foreground — marks user as online.
  Future<void> setOnline() async {
    final uid = currentUid;
    if (uid == null) return;
    await _db.collection('users').doc(uid).update({
      'isOnline': true,
      'lastSeen': FieldValue.serverTimestamp(),
    });
  }

  /// Call when app goes to background — marks user as offline.
  Future<void> setOffline() async {
    final uid = currentUid;
    if (uid == null) return;
    await _db.collection('users').doc(uid).update({
      'isOnline': false,
      'lastSeen': FieldValue.serverTimestamp(),
    });
  }

  /// Stream of a single user's online status.
  /// Treats user as offline if lastSeen is more than 5 minutes ago.
  Stream<Map<String, dynamic>?> getUserPresenceStream(String uid) {
    return _db.collection('users').doc(uid).snapshots().map((doc) {
      if (!doc.exists) return null;
      final data = doc.data()!;
      // Auto-expire online status if lastSeen is stale (> 5 minutes)
      final lastSeen = data['lastSeen'];
      if (data['isOnline'] == true && lastSeen != null) {
        try {
          final dt = (lastSeen as Timestamp).toDate();
          if (DateTime.now().difference(dt).inMinutes > 5) {
            data['isOnline'] = false;
          }
        } catch (_) {}
      }
      return data;
    });
  }

  // ─── USERS ────────────────────────────────────────────────────────────────

  Future<void> saveUserProfile(String name, String email) async {
    final uid = currentUid;
    if (uid == null) return;
    await _db.collection('users').doc(uid).set({
      'uid': uid,
      'name': name,
      'email': email,
      'isOnline': true,
      'lastSeen': FieldValue.serverTimestamp(),
      'createdAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
    await _auth.currentUser?.updateDisplayName(name);
  }

  /// All users except current user.
  Stream<List<Map<String, dynamic>>> getAllUsersStream() {
    return _db
        .collection('users')
        .where('uid', isNotEqualTo: currentUid)
        .snapshots()
        .map((snap) => snap.docs.map((d) => d.data()).toList());
  }

  /// Users not yet in a conversation with current user — for suggestions.
  Future<List<Map<String, dynamic>>> getSuggestedUsers() async {
    final uid = currentUid;
    if (uid == null) return [];

    // Get all users
    final allUsers = await _db
        .collection('users')
        .where('uid', isNotEqualTo: uid)
        .get();

    // Get existing conversation partners
    final convSnap = await _db
        .collection('conversations')
        .where('participants', arrayContains: uid)
        .get();

    final chattedUids = <String>{};
    for (final doc in convSnap.docs) {
      final participants = List<String>.from(doc['participants']);
      for (final p in participants) {
        if (p != uid) chattedUids.add(p);
      }
    }

    // Return users not yet chatted with
    return allUsers.docs
        .map((d) => d.data())
        .where((u) => !chattedUids.contains(u['uid']))
        .toList();
  }

  // ─── CONVERSATIONS ────────────────────────────────────────────────────────

  Future<String> getOrCreateConversation({
    required String otherUid,
    required String otherName,
  }) async {
    final uid = currentUid!;
    final myName = currentName ?? 'Unknown';

    final existing = await _db
        .collection('conversations')
        .where('participants', arrayContains: uid)
        .get();

    for (final doc in existing.docs) {
      final participants = List<String>.from(doc['participants']);
      if (participants.contains(otherUid)) return doc.id;
    }

    final ref = await _db.collection('conversations').add({
      'participants': [uid, otherUid],
      'participantNames': {uid: myName, otherUid: otherName},
      'lastMessage': '',
      'lastMessageTime': FieldValue.serverTimestamp(),
      'createdAt': FieldValue.serverTimestamp(),
    });

    return ref.id;
  }

  Stream<List<Map<String, dynamic>>> getMyConversationsStream() {
    final uid = currentUid;
    if (uid == null) return const Stream.empty();

    return _db
        .collection('conversations')
        .where('participants', arrayContains: uid)
        .orderBy('lastMessageTime', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map((d) {
              final data = d.data();
              data['id'] = d.id;
              return data;
            }).toList());
  }

  // ─── MESSAGES ─────────────────────────────────────────────────────────────

  /// Send a text message.
  Future<void> sendMessage({
    required String conversationId,
    required String text,
  }) async {
    final uid = currentUid!;
    final name = currentName ?? 'Unknown';
    final now = FieldValue.serverTimestamp();

    await _db
        .collection('conversations')
        .doc(conversationId)
        .collection('messages')
        .add({
      'senderId': uid,
      'senderName': name,
      'text': text,
      'type': 'text',
      'sentAt': now,
      'isRead': false,
    });

    await _db.collection('conversations').doc(conversationId).update({
      'lastMessage': text,
      'lastMessageTime': now,
    });
  }

  /// Compress and store image as base64 directly in Firestore.
  /// Works on the free Spark plan — no Firebase Storage needed.
  Future<void> sendMediaMessage({
    required String conversationId,
    required File file,
    required String messageType, // 'image'
  }) async {
    final uid = currentUid!;
    final name = currentName ?? 'Unknown';
    final now = FieldValue.serverTimestamp();

    // Read and encode the file as base64
    final bytes = await file.readAsBytes();

    // Firestore document limit is 1MB — compress if needed
    if (bytes.lengthInBytes > 900000) {
      throw Exception(
          'Image is too large. Please choose a smaller image (under 900KB).');
    }

    final base64Data = base64Encode(bytes);
    final preview = messageType == 'image' ? '📷 Image' : '📎 File';

    await _db
        .collection('conversations')
        .doc(conversationId)
        .collection('messages')
        .add({
      'senderId': uid,
      'senderName': name,
      'text': preview,
      'mediaBase64': base64Data,
      'type': messageType,
      'sentAt': now,
      'isRead': false,
    });

    await _db.collection('conversations').doc(conversationId).update({
      'lastMessage': preview,
      'lastMessageTime': now,
    });
  }

  /// Send a PDF file — stored as base64 in Firestore (free plan).
  Future<void> sendPdfMessage({
    required String conversationId,
    required File file,
    required String fileName,
  }) async {
    final uid = currentUid!;
    final name = currentName ?? 'Unknown';
    final now = FieldValue.serverTimestamp();

    final bytes = await file.readAsBytes();
    if (bytes.lengthInBytes > 900000) {
      throw Exception(
          'PDF is too large (max 900KB). Please compress it first.');
    }

    final base64Data = base64Encode(bytes);

    await _db
        .collection('conversations')
        .doc(conversationId)
        .collection('messages')
        .add({
      'senderId': uid,
      'senderName': name,
      'text': '📄 $fileName',
      'mediaBase64': base64Data,
      'fileName': fileName,
      'type': 'pdf',
      'sentAt': now,
      'isRead': false,
    });

    await _db.collection('conversations').doc(conversationId).update({
      'lastMessage': '📄 $fileName',
      'lastMessageTime': now,
    });
  }

  Stream<List<Map<String, dynamic>>> getMessagesStream(String conversationId) {
    return _db
        .collection('conversations')
        .doc(conversationId)
        .collection('messages')
        .snapshots()
        .map((snap) {
          final docs = snap.docs.map((d) {
            final data = d.data();
            data['id'] = d.id;
            return data;
          }).toList();
          // Sort by sentAt on the client — avoids needing a Firestore index
          docs.sort((a, b) {
            final aTime = a['sentAt'];
            final bTime = b['sentAt'];
            if (aTime == null) return -1;
            if (bTime == null) return 1;
            try {
              return (aTime as Timestamp)
                  .compareTo(bTime as Timestamp);
            } catch (_) {
              return 0;
            }
          });
          return docs;
        });
  }

  Future<void> markAsRead(String conversationId) async {
    final uid = currentUid;
    final unread = await _db
        .collection('conversations')
        .doc(conversationId)
        .collection('messages')
        .where('isRead', isEqualTo: false)
        .where('senderId', isNotEqualTo: uid)
        .get();

    final batch = _db.batch();
    for (final doc in unread.docs) {
      batch.update(doc.reference, {'isRead': true});
    }
    await batch.commit();
  }

  // ─── HELPERS ──────────────────────────────────────────────────────────────

  String getOtherPersonName(Map<String, dynamic> conversation) {
    final uid = currentUid!;
    final names =
        Map<String, String>.from(conversation['participantNames'] ?? {});
    names.remove(uid);
    return names.values.firstOrNull ?? 'Unknown';
  }

  String getOtherPersonUid(Map<String, dynamic> conversation) {
    final uid = currentUid!;
    final participants = List<String>.from(conversation['participants'] ?? []);
    participants.remove(uid);
    return participants.firstOrNull ?? '';
  }

  /// Format last seen timestamp to human-readable string.
  String formatLastSeen(dynamic lastSeen) {
    if (lastSeen == null) return 'last seen recently';
    try {
      final dt = (lastSeen as Timestamp).toDate();
      final now = DateTime.now();
      final diff = now.difference(dt);
      if (diff.inMinutes < 1) return 'just now';
      if (diff.inMinutes < 60) return 'last seen ${diff.inMinutes}m ago';
      if (diff.inHours < 24) return 'last seen ${diff.inHours}h ago';
      return 'last seen ${diff.inDays}d ago';
    } catch (_) {
      return 'last seen recently';
    }
  }
}
