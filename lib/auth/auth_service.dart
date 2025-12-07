import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<User?> login(String email, String password) async {
    try {
      UserCredential userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return userCredential.user;
    } catch (e) {
      print('Login failed: $e');
      return null;
    }
  }

  Future<User?> register(
    String email,
    String password,
    String name,
    String npm,
    String prodi,
  ) async {
    try {
      UserCredential userCredential =
          await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      User? user = userCredential.user;

      if (user != null) {
        await _db.collection('users').doc(user.uid).set({
          'name': name,
          'npm': npm,
          'prodi': prodi,
          'email': email,
          'createdAt': FieldValue.serverTimestamp(),
        });

        await user.updateDisplayName(name);
      }

      return user;
    } catch (e) {
      print('Registration failed: $e');
      return null;
    }
  }

  Future<void> logout() async {
    await _auth.signOut();
  }
}


























