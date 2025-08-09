import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/services.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // 🚀 Sign Up with Email/Password
  Future<UserCredential> signUpWithEmailPassword(
    String email,
    String password,
  ) async {
    try {
      // 1. Create user in Firebase Auth
      final UserCredential userCredential =
          await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      // 2. Verify user creation
      final User? user = userCredential.user;
      if (user == null) throw Exception('User account creation failed');

      // 3. Send verification email
      await user.sendEmailVerification();

      // 4. Save user data to Firestore (without transaction)
      await _firestore.collection('Users').doc(user.uid).set({
        'email': email,
        'uid': user.uid,
        'createdAt': FieldValue.serverTimestamp(),
        'emailVerified': false,
        'lastLogin': null,
      });

      return userCredential;
    } on FirebaseAuthException catch (e) {
      // Handle specific auth errors
      throw _handleAuthError(e);
    } on FirebaseException catch (e) {
      // Handle Firestore errors
      throw Exception('Database error: ${e.message}');
    } catch (e) {
      // Generic error fallback
      throw Exception('Registration failed: ${e.toString()}');
    }
  }

  // 🔐 Sign In with Email/Password
  Future<UserCredential> signInWithEmailPassword(
    String email,
    String password,
  ) async {
    try {
      final UserCredential userCredential =
          await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      

      return userCredential;
    } on FirebaseAuthException catch (e) {
      // Firebase-specific errors
      throw _handleAuthError(e);
    } on PlatformException catch (e) {
      // Device/OS-level platform errors (less common in auth, but possible)
      throw Exception('Platform error: ${e.message}');
    } catch (e) {
      // Any other unknown error
      throw Exception('Something went wrong: ${e.toString()}');
    }
  }

  // 🚪 Sign Out
  Future<void> signOut() async {
    await _auth.signOut();
  }

  // 💀 Delete Account (with reauthentication)
  Future<void> deleteAccount(String currentPassword) async {
    final User? user = _auth.currentUser;
    if (user == null) throw Exception('No user logged in.');

    // Reauthenticate
    final AuthCredential credential = EmailAuthProvider.credential(
      email: user.email!,
      password: currentPassword,
    );
    await user.reauthenticateWithCredential(credential);

    // Delete Firestore data (if exists)
    await _firestore.collection('Users').doc(user.uid).delete();

    // Delete auth account
    await user.delete();
  }

  // 🎯 Get Current User
  User? getCurrentUser() {
    return _auth.currentUser;
  }

  // 🔥 Resend Verification Email
  Future<void> resendVerificationEmail() async {
    final User? user = _auth.currentUser;
    if (user == null) throw Exception('No user logged in.');
    await user.sendEmailVerification();
  }

  // 🛑 Error Handler (Private)
  String _handleAuthError(FirebaseAuthException e) {
    switch (e.code) {
      case 'email-already-in-use':
        return 'Email already in use.';
      case 'invalid-email':
        return 'Invalid email format.';
      case 'weak-password':
        return 'Password must be 8+ characters.';
      case 'user-not-found':
        return 'No account found for this email.';
      case 'wrong-password':
        return 'Incorrect password.';
      case 'network-request-failed':
        return 'No internet connection.';
      default:
        return 'Error: ${e.message}';
    }
  }
}
