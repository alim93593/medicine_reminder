import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/user_model.dart';

class AuthRemoteDataSource {
  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  AuthRemoteDataSource(this._auth, this._firestore);

  Future<UserModel> login(String email, String password) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    final user = credential.user;
    if (user == null) throw Exception('Login failed');
    final doc = await _firestore.collection('users').doc(user.uid).get();
    if (doc.exists) {
      return UserModel.fromJson(doc.data()!..['id'] = user.uid);
    }
    return _buildUserModel(user);
  }

  Future<UserModel> register({
    required String email,
    required String password,
    required String name,
    DateTime? dateOfBirth,
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    final user = credential.user;
    if (user == null) throw Exception('Registration failed');

    await user.updateDisplayName(name);
    await user.reload();

    final userModel = _buildUserModel(user, dateOfBirth: dateOfBirth);

    await _firestore.collection('users').doc(user.uid).set(userModel.toJson());

    return userModel;
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }

  UserModel? getCurrentUser() {
    final user = _auth.currentUser;
    if (user == null) return null;
    return _buildUserModel(user);
  }

  Future<UserModel?> loadCurrentUserFromFirestore() async {
    final user = _auth.currentUser;
    if (user == null) return null;
    final doc = await _firestore.collection('users').doc(user.uid).get();
    if (!doc.exists) return _buildUserModel(user);
    return UserModel.fromJson(doc.data()!..['id'] = user.uid);
  }

  UserModel _buildUserModel(User user, {DateTime? dateOfBirth}) {
    return UserModel(
      id: user.uid,
      email: user.email ?? '',
      name: user.displayName ?? user.email?.split('@').first ?? '',
      photoUrl: user.photoURL,
      dateOfBirth: dateOfBirth,
    );
  }
}
