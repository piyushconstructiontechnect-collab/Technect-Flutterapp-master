import "dart:developer";

import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

// Google Sign-In Service Class
class GoogleSignInService {
  static final FirebaseAuth _auth = FirebaseAuth.instance;
  static final GoogleSignIn _googleSignIn = GoogleSignIn.instance;

  static Future<void> _initialize() async {
    // Only pass serverClientId so that the Android plugin falls back to standard config.
    // Explicitly giving a clientId will break the google-services.json routing.
    await _googleSignIn.initialize(
      serverClientId: '102792963565-6lt7t0nfjn2lkd1ocihbmk9hmaj3ph2n.apps.googleusercontent.com',
    );
  }

  static Future<User?> signInWithGoogle() async {
    try {
      await _initialize();
      log("Start google sign");
      // Simple sign-out to clear any existing state
      //await _googleSignIn.signOut();
      log("google Sign In");
      final GoogleSignInAccount googleUser = await _googleSignIn.authenticate();
      log("Done Auth");
      final GoogleSignInAuthentication googleAuth = googleUser.authentication;
      log("ID token ${googleAuth.idToken}");
      final credential = GoogleAuthProvider.credential(idToken: googleAuth.idToken);

      final UserCredential userCredential = await _auth.signInWithCredential(credential);

      return userCredential.user;
    } on GoogleSignInException catch (e) {
      // Handle specific error cases
      switch (e.code) {
        case GoogleSignInExceptionCode.canceled:
          return null; // Return null instead of throwing
        default:
          rethrow;
      }
    } catch (e) {
      rethrow;
    }
  }

  // Sign out
  static Future<void> signOut() async {
    try {
      await _googleSignIn.signOut();
      await _auth.signOut();
    } catch (e) {
      rethrow;
    }
  }

  // Get current user
  static User? getCurrentUser() {
    return _auth.currentUser;
  }

  /// Triggers Google Sign-In and returns the raw idToken to send to our backend.
  /// Returns null if the user cancelled.
  static Future<String?> getIdToken() async {
    try {
      await _initialize();
      log("🔵 Google Sign-In: starting authenticate()");
      final GoogleSignInAccount googleUser = await _googleSignIn.authenticate();
      log("🔵 Google Sign-In: got account — ${googleUser.email}");
      final GoogleSignInAuthentication googleAuth = googleUser.authentication;
      final idToken = googleAuth.idToken;
      log("🔵 Google Sign-In: idToken = $idToken");
      return idToken;
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) {
        log("🔵 Google Sign-In: cancelled by user");
        return null;
      }
      log("🔴 Google Sign-In error: $e");
      rethrow;
    } catch (e) {
      log("🔴 Google Sign-In unexpected error: $e");
      rethrow;
    }
  }
}
