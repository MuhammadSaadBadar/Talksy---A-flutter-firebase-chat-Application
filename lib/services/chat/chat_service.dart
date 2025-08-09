import 'package:talksy/models/message.dart';
import 'package:talksy/services/auth/auth_sevice.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:uuid/uuid.dart';

class ChatService {
  // Instance of Firestore-----------
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final AuthService _authService = AuthService();

  Stream<QuerySnapshot> getUserChatRooms(String userId) {
    return _firestore
        .collection('ChatRooms')
        .where('participants', arrayContains: userId)
        .orderBy('lastMessageTimestamp', descending: true)
        .snapshots();
  }

  Stream<List<Map<String, dynamic>>> getActiveChats(String currentUserId) {
    return _firestore
        .collection('ChatRooms')
        .snapshots()
        .asyncMap((snapshot) async {
      List<Map<String, dynamic>> users = [];

      for (var doc in snapshot.docs) {
        final chatRoomId = doc.id;
        if (!chatRoomId.contains(currentUserId)) continue;

        List<String> ids = chatRoomId.split('_');
        String otherUserId = ids.firstWhere((id) => id != currentUserId);

        final userDoc =
            await _firestore.collection('Users').doc(otherUserId).get();
        if (!userDoc.exists) continue;

        final userData = userDoc.data()!;
        users.add({
          ...userData,
          'uid': otherUserId,
          'lastMessageTimestamp': doc.data()['lastMessageTimestamp'],
          'lastMessage': doc.data()['lastMessage'],
        });
      }

      users.sort((a, b) {
        final aTime = a['lastMessageTimestamp'] ?? Timestamp(0, 0);
        final bTime = b['lastMessageTimestamp'] ?? Timestamp(0, 0);
        return bTime.compareTo(aTime);
      });

      return users;
    });
  }

//-------------------------
//Delete chat---------------------
// ----------------------
  Future<void> deleteChat({
    required String currentUserId,
    required String otherUserId,
  }) async {
    try {
      // Delete all messages and the chat room
      await deleteEntireChat(currentUserId, otherUserId);

      // Optionally (if you store metadata elsewhere like chat list)
      final chatId = getChatId(currentUserId, otherUserId);

      await FirebaseFirestore.instance
          .collection('ChatRooms')
          .doc(chatId)
          .delete();

      print('Chat deleted successfully');
    } catch (e) {
      print('Error deleting chat: $e');
    }
  }

  //receive messages---------------------
  Stream<QuerySnapshot> getMessages(String userId, otheruserId) {
    //chat room ID
    List<String> ids = [userId, otheruserId];
    ids.sort(); // Sort to ensure consistent chat room ID
    String chatRoomId = ids.join('_');

    return _firestore
        .collection('ChatRooms')
        .doc(chatRoomId)
        .collection('Messages')
        .orderBy(
          'timestamp',
        )
        .snapshots();
  }

//get user by email---------------------
  Future<Map<String, dynamic>?> getUserByEmail(
      String email, String currentUserEmail) async {
    try {
      // Prevent searching for yourself
      if (email == currentUserEmail) return null;

      final query = await FirebaseFirestore.instance
          .collection('Users')
          .where('email', isEqualTo: email)
          .get();

      if (query.docs.isNotEmpty) {
        print('User found: ${query.docs.first.data()}');
        return query.docs.first.data();
      } else {
        print('User not found');
        return null;
      }
    } catch (e) {
      print('Error checking user by email: $e');
      return null;
    }
  }

  //send a message---------------------
  Future<void> sendMessage({
    required String receiverId,
    String? message,
    String? imageUrl,
  }) async {
    final currentUserId = _authService.getCurrentUser()!.uid;
    final currentUserEmail = _authService.getCurrentUser()!.email!;
    final timestamp = Timestamp.fromDate(DateTime.now());

    // Create message object
    Message newMessage = Message(
      senderId: currentUserId,
      receiverId: receiverId,
      text: message ?? '',
      imageUrl: imageUrl,
      timestamp: timestamp,
    );

    // Create chatRoomId
    List<String> ids = [currentUserId, receiverId];
    ids.sort();
    String chatRoomId = ids.join('_');

    // Save message to Messages subcollection
    await _firestore
        .collection('ChatRooms')
        .doc(chatRoomId)
        .collection('Messages')
        .add(newMessage.toMap());

    // Update chatroom metadata
    await _firestore.collection('ChatRooms').doc(chatRoomId).set({
      'lastMessage': message?.isNotEmpty == true
          ? message
          : (imageUrl != null ? "📷 Image" : ''),
      'lastMessageSender': currentUserEmail,
      'lastMessageTimestamp': timestamp,
      'participants': ids,
    }, SetOptions(merge: true));
  }

  /// Deletes all messages in a chat room and the chat room itself
  Future<void> deleteEntireChat(
      String currentUserId, String otherUserId) async {
    final chatRoomId = getChatId(currentUserId, otherUserId);

    final messages = await _firestore
        .collection('ChatRooms')
        .doc(chatRoomId)
        .collection('Messages')
        .get();

    for (var doc in messages.docs) {
      await doc.reference.delete();
    }

    // Finally delete the chatRoom document
    await _firestore.collection('ChatRooms').doc(chatRoomId).delete();
  }

  /// Helper method to generate a consistent chat room ID for two users
  String getChatId(String userId1, String userId2) {
    List<String> ids = [userId1, userId2];
    ids.sort();
    return ids.join('_');
  }

  String _getChatRoomId(String user1, String user2) {
    return user1.hashCode <= user2.hashCode
        ? '$user1\_$user2'
        : '$user2\_$user1';
  }
}
