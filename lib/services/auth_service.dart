import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // --- Getters and Streams ---

  // Getter to retrieve information for the currently logged-in user (User object or null)
  User? get currentUser => _auth.currentUser;

  // Stream to listen for authentication status changes (login/logout)
  // This stream will send the value User upon login, and null upon logout
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // --- Authentication Methods ---

  // Function to log in using email and password
  Future<UserCredential> signIn(String email, String password) async {
    try {
      UserCredential userCredential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );
      print("AuthService: User signed in: ${userCredential.user?.uid}");
      return userCredential;
    } on FirebaseAuthException catch (e) {
      print("AuthService: Error signing in - ${e.code}: ${e.message}");
      throw Exception(e.message ?? "An unknown error occurred during sign in.");
    } catch (e) {
      print("AuthService: Unexpected error signing in: ${e.toString()}");
      throw Exception("An unexpected error occurred: ${e.toString()}");
    }
  }

  // Function to create a new account using email and password
  Future<UserCredential> signUp(String email, String password) async {
    try {
      UserCredential userCredential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );
      print("AuthService: User signed up: ${userCredential.user?.uid}");
      return userCredential;
    } on FirebaseAuthException catch (e) {
      print("AuthService: Error signing up - ${e.code}: ${e.message}");
      throw Exception(e.message ?? "An unknown error occurred during sign up.");
    } catch (e) {
      print("AuthService: Unexpected error signing up: ${e.toString()}");
      throw Exception("An unexpected error occurred: ${e.toString()}");
    }
  }

  // Function to send an email to reset the password
  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
      print("AuthService: Password reset email sent to $email");
    } on FirebaseAuthException catch (e) {
      print("AuthService: Error sending reset email - ${e.code}: ${e.message}");
      throw Exception(e.message ?? "An unknown error occurred sending reset email.");
    } catch (e) {
      print("AuthService: Unexpected error sending reset email: ${e.toString()}");
      throw Exception("An unexpected error occurred: ${e.toString()}");
    }
  }

  // Logout function
  Future<void> signOut() async {
    try {
      await _auth.signOut();
      print("AuthService: User signed out successfully.");
    } catch (e) {
      print("Error signing out: $e");

    }
  }
}