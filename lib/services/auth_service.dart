import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  User? get currentUser => _auth.currentUser;
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Register with Email & Password
  Future<UserCredential?> registerWithEmail({
    required String email,
    required String password,
    required String fullName,
  }) async {
    try {
      final creds = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (creds.user != null) {
        await creds.user!.updateDisplayName(fullName);
        // Create user document in Cloud Firestore
        await _db.collection('users').doc(creds.user!.uid).set({
          'name': fullName,
          'email': email,
          'isProMember': false,
          'householdSize': 4,
          'dietaryPreferences': ['Halal'],
          'createdAt': FieldValue.serverTimestamp(),
        });
      }
      return creds;
    } catch (e) {
      rethrow;
    }
  }

  // Login with Email & Password
  Future<UserCredential?> loginWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      return await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
    } catch (e) {
      rethrow;
    }
  }

  // Update PRO status in Cloud Firestore
  Future<void> updateUserProStatus(String userId, bool isPro) async {
    await _db.collection('users').doc(userId).set({
      'isProMember': isPro,
      'proActivatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  // Fetch User Document
  Future<DocumentSnapshot<Map<String, dynamic>>?> getUserProfile(String userId) async {
    return await _db.collection('users').doc(userId).get();
  }

  // Logout
  Future<void> logout() async {
    await _auth.signOut();
  }
}
