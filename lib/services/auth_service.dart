import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/app_user.dart';

/// Sign-up, login, logout, remember me and password recovery.
class AuthService {
  static final instance = AuthService();
  final _auth = FirebaseAuth.instance;
  final _users = FirebaseFirestore.instance.collection('users');

  // Owner (admin) shortcut: username "admin", password "admin". Firebase needs
  // a real email and 6+ characters, so it maps to a hidden owner account.
  static const adminUsername = 'admin', _adminEmail = 'admin@padel-rental.app';

  User? get currentUser => _auth.currentUser;
  Stream<User?> authChanges() => _auth.authStateChanges();

  /// Live profile (name, role, ...) of a user.
  Stream<AppUser?> profileStream(String uid) => _users
      .doc(uid)
      .snapshots()
      .map((doc) => doc.exists ? AppUser.fromDoc(doc) : null);

  /// Profile of the logged in user.
  Future<AppUser?> currentProfile() async =>
      currentUser == null ? null : profileStream(currentUser!.uid).first;

  /// Creates the Firebase Auth account and saves the profile in Firestore.
  Future<void> signUp(AppUser profile, String password) async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: profile.email,
      password: password,
    );
    await _users.doc(cred.user!.uid).set({
      ...profile.toMap(),
      'createdAt': FieldValue.serverTimestamp(),
    });
    await cred.user!.updateDisplayName(profile.name);
    await _saveRememberMe(true, profile.email);
  }

  Future<void> login(String email, String password, bool rememberMe) async {
    final isAdmin = email.trim().toLowerCase() == adminUsername;
    await _auth.signInWithEmailAndPassword(
      email: isAdmin ? _adminEmail : email.trim(),
      password: isAdmin ? '$password-padel' : password,
    );
    await _saveRememberMe(rememberMe, email.trim());
  }

  Future<void> sendPasswordReset(String email) =>
      _auth.sendPasswordResetEmail(email: email.trim());

  Future<void> logout() => _auth.signOut();

  // ---------- Remember me (saved on the phone) ----------
  Future<void> _saveRememberMe(bool remember, String email) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('remember_me', remember);
    remember
        ? await prefs.setString('saved_email', email)
        : await prefs.remove('saved_email');
  }

  /// Email to pre-fill on the login screen.
  Future<String?> savedEmail() async =>
      (await SharedPreferences.getInstance()).getString('saved_email');

  /// On app start: if "remember me" was OFF, log out (user must log in again).
  Future<void> applyRememberMeOnStartup() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool('remember_me') != true) await _auth.signOut();
  }

  /// Readable text for Firebase errors.
  static String errorMessage(Object e) {
    if (e is! FirebaseAuthException) return '$e';
    return switch (e.code) {
      'invalid-email' => 'The email address is not valid.',
      'user-not-found' ||
      'wrong-password' ||
      'invalid-credential' => 'Wrong email or password.',
      'email-already-in-use' => 'An account already exists with this email.',
      'weak-password' => 'The password is too weak.',
      'too-many-requests' => 'Too many attempts. Try again later.',
      'network-request-failed' => 'No internet connection.',
      _ => e.message ?? 'Authentication error.',
    };
  }
}
