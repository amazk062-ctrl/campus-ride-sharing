import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter/foundation.dart';

// Student account
class AppUser {
  AppUser({
    required this.name,
    required this.email,
    required this.gender,
    required this.role,
    this.uid = '',
  });

  final String uid;
  String name;
  final String email;
  final String gender;
  String role;
}

class AuthService {
  static final FirebaseAuth _auth = FirebaseAuth.instance;
  static final FirebaseFirestore _db = FirebaseFirestore.instance;

  static AppUser? currentUser;

  static final Future<void> _googleInitialization =
      GoogleSignIn.instance.initialize(
    clientId:
        '100747992764-p5p3130cf4mml7rlsg8kbt1smnu8jrk4.apps.googleusercontent.com',
  );

  // ================= GOOGLE CREDENTIAL =================

  static Future<UserCredential> _getGoogleCredential() async {
    if (kIsWeb) {
      final provider = GoogleAuthProvider();
      provider.addScope('email');

      return await _auth.signInWithPopup(provider);
    }

    await _googleInitialization;

    final googleUser = await GoogleSignIn.instance.authenticate();
    final googleAuth = googleUser.authentication;

    final credential = GoogleAuthProvider.credential(
      idToken: googleAuth.idToken,
    );

    return await _auth.signInWithCredential(credential);
  }

  // ================= LOAD USER PROFILE =================

  static Future<bool> _loadUserProfile(User firebaseUser) async {
    final document = await _db.collection('users').doc(firebaseUser.uid).get();

    if (!document.exists || document.data() == null) {
      return false;
    }

    final data = document.data()!;

    currentUser = AppUser(
      uid: firebaseUser.uid,
      name: data['name'] as String? ?? firebaseUser.displayName ?? '',
      email: data['email'] as String? ?? firebaseUser.email ?? '',
      gender: data['gender'] as String? ?? 'Male',
      role: data['role'] as String? ?? 'Passenger',
    );

    return true;
  }

  // ================= RESTORE LOGIN SESSION =================

  static Future<bool> restoreSession() async {
    final firebaseUser = _auth.currentUser;

    if (firebaseUser == null) {
      currentUser = null;
      return false;
    }

    try {
      final loaded = await _loadUserProfile(firebaseUser);

      if (!loaded) {
        await _auth.signOut();
        currentUser = null;
        return false;
      }

      return true;
    } catch (e) {
      currentUser = null;
      return false;
    }
  }

  // ================= SAVE NEW GOOGLE USER =================

  static Future<void> _saveGoogleUser({
    required User firebaseUser,
    required String gender,
    required String role,
  }) async {
    final user = AppUser(
      uid: firebaseUser.uid,
      name: firebaseUser.displayName ?? 'Student',
      email: firebaseUser.email ?? '',
      gender: gender,
      role: role,
    );

    await _db.collection('users').doc(firebaseUser.uid).set({
      'uid': user.uid,
      'name': user.name,
      'email': user.email,
      'gender': user.gender,
      'role': user.role,
      'createdAt': FieldValue.serverTimestamp(),
    });

    currentUser = user;
  }

  // ================= REGISTER =================

  static Future<String?> register({
    required String name,
    required String email,
    required String gender,
    required String role,
    required String password,
  }) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim().toLowerCase(),
        password: password,
      );

      final uid = credential.user!.uid;

      final user = AppUser(
        uid: uid,
        name: name.trim(),
        email: email.trim().toLowerCase(),
        gender: gender,
        role: role,
      );

      await _db.collection('users').doc(uid).set({
        'uid': uid,
        'name': user.name,
        'email': user.email,
        'gender': user.gender,
        'role': user.role,
        'createdAt': FieldValue.serverTimestamp(),
      });

      currentUser = user;
      return null;
    } on FirebaseAuthException catch (e) {
      switch (e.code) {
        case 'email-already-in-use':
          return 'This email is already registered.';
        case 'invalid-email':
          return 'Please enter a valid email address.';
        case 'weak-password':
          return 'Password must be stronger.';
        case 'network-request-failed':
          return 'Please check your internet connection.';
        default:
          return e.message ?? 'Registration failed.';
      }
    } on FirebaseException catch (e) {
      return 'Profile could not be saved: ${e.message}';
    } catch (e) {
      return 'Something went wrong: $e';
    }
  }

  // ================= LOGIN =================

  static Future<String?> login(
    String email,
    String password,
  ) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email.trim().toLowerCase(),
        password: password,
      );

      final loaded = await _loadUserProfile(credential.user!);

      if (!loaded) {
        await _auth.signOut();
        currentUser = null;
        return 'User profile not found. Please contact support.';
      }

      return null;
    } on FirebaseAuthException catch (e) {
      switch (e.code) {
        case 'user-not-found':
        case 'wrong-password':
        case 'invalid-credential':
          return 'Wrong email or password.';
        case 'invalid-email':
          return 'Please enter a valid email address.';
        case 'user-disabled':
          return 'This account has been disabled.';
        case 'network-request-failed':
          return 'Please check your internet connection.';
        default:
          return e.message ?? 'Login failed.';
      }
    } on FirebaseException catch (e) {
      return 'Could not load profile: ${e.message}';
    } catch (e) {
      return 'Something went wrong: $e';
    }
  }

  // ================= GOOGLE LOGIN =================

  static Future<String?> signInWithGoogle() async {
    try {
      final credential = await _getGoogleCredential();
      final firebaseUser = credential.user;

      if (firebaseUser == null) {
        return 'Google sign-in failed.';
      }

      final loaded = await _loadUserProfile(firebaseUser);

      if (!loaded) {
        await _auth.signOut();
        currentUser = null;
        return 'NEW_GOOGLE_USER';
      }

      return null;
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) {
        return 'Google sign-in cancelled.';
      }
      return 'Google sign-in failed: ${e.description ?? e.code.name}';
    } on FirebaseAuthException catch (e) {
      return e.message ?? 'Google authentication failed.';
    } on FirebaseException catch (e) {
      return 'Could not load profile: ${e.message}';
    } catch (e) {
      return 'Something went wrong: $e';
    }
  }

  // ================= GOOGLE REGISTRATION =================

  static Future<String?> registerWithGoogle({
    required String gender,
    required String role,
  }) async {
    try {
      final credential = await _getGoogleCredential();
      final firebaseUser = credential.user;

      if (firebaseUser == null) {
        return 'Google registration failed.';
      }

      final loaded = await _loadUserProfile(firebaseUser);

      if (loaded) {
        return null;
      }

      await _saveGoogleUser(
        firebaseUser: firebaseUser,
        gender: gender,
        role: role,
      );

      return null;
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) {
        return 'Google registration cancelled.';
      }
      return 'Google registration failed: ${e.description ?? e.code.name}';
    } on FirebaseAuthException catch (e) {
      return e.message ?? 'Google registration failed.';
    } on FirebaseException catch (e) {
      return 'Profile could not be saved: ${e.message}';
    } catch (e) {
      return 'Something went wrong: $e';
    }
  }

  // ================= FORGOT PASSWORD =================

  static Future<void> sendPasswordResetEmail(String email) async {
    await _auth.sendPasswordResetEmail(
      email: email.trim().toLowerCase(),
    );
  }

  // ================= LOGOUT =================

  static Future<void> logout() async {
    await _auth.signOut();

    if (!kIsWeb) {
      await GoogleSignIn.instance.signOut();
    }

    currentUser = null;
  }

  // ================= UPDATE PROFILE =================

  static Future<String?> updateProfile({
    required String name,
    required String role,
  }) async {
    try {
      final user = _auth.currentUser;

      if (user == null || currentUser == null) {
        return 'Please login first.';
      }

      await _db.collection('users').doc(user.uid).update({
        'name': name.trim(),
        'role': role,
      });

      currentUser!.name = name.trim();
      currentUser!.role = role;

      return null;
    } on FirebaseException catch (e) {
      return 'Profile update failed: ${e.message}';
    } catch (e) {
      return 'Something went wrong: $e';
    }
  }
}
