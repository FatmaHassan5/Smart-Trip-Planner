import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

/// AuthService
///
/// Handles all Firebase Authentication operations: signing up,
/// signing in (email/password and Google), signing out, password
/// reset, and email verification. Every screen talks to this class
/// only, never to FirebaseAuth directly.
class AuthService {
  AuthService._();
  static final AuthService instance = AuthService._();

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();

  /// The currently signed-in user (null if no one is logged in)
  User? get currentUser => _auth.currentUser;

  /// Stream that fires whenever the sign-in state changes
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // ─── Sign Up ────────────────────────────────────────────────────────────

  /// Creates a new account with email and password, saves the full
  /// name as displayName, and sends a verification email.
  Future<UserCredential> signUp({
    required String email,
    required String password,
    required String fullName,
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    await credential.user?.updateDisplayName(fullName.trim());
    await credential.user?.reload();

    // Send the verification email right after account creation
    await credential.user?.sendEmailVerification();

    return credential;
  }

  // ─── Sign In ────────────────────────────────────────────────────────────

  /// Signs in with an email and password that already exist
  Future<UserCredential> signIn({
    required String email,
    required String password,
  }) {
    return _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  /// Signs in (or signs up, if it's the first time) with Google.
  /// Google accounts are already verified, so no extra email
  /// verification step is needed for this path.
  Future<UserCredential> signInWithGoogle() async {
    final googleUser = await _googleSignIn.signIn();

    if (googleUser == null) {
      // The user closed the Google account picker without choosing one
      throw FirebaseAuthException(
        code: 'sign-in-cancelled',
        message: 'Google sign-in was cancelled',
      );
    }

    final googleAuth = await googleUser.authentication;
    final credential = GoogleAuthProvider.credential(
      accessToken: googleAuth.accessToken,
      idToken: googleAuth.idToken,
    );

    return _auth.signInWithCredential(credential);
  }

  // ─── Sign Out ───────────────────────────────────────────────────────────

  Future<void> signOut() async {
    // Sign out of Google too, otherwise the account picker is skipped
    // next time and it silently logs back in with the same account.
    if (await _googleSignIn.isSignedIn()) {
      await _googleSignIn.signOut();
    }
    await _auth.signOut();
  }

  // ─── Password reset ─────────────────────────────────────────────────────

  Future<void> sendPasswordResetEmail(String email) {
    return _auth.sendPasswordResetEmail(email: email.trim());
  }

  // ─── Email verification ────────────────────────────────────────────────

  /// Resends the verification email to the currently signed-in user
  Future<void> resendVerificationEmail() async {
    final user = _auth.currentUser;
    if (user != null && !user.emailVerified) {
      await user.sendEmailVerification();
    }
  }

  /// Reloads the current user from Firebase's servers and returns
  /// whether their email is verified now (used for a manual
  /// "I've verified, check again" button).
  Future<bool> checkEmailVerified() async {
    final user = _auth.currentUser;
    if (user == null) return false;
    await user.reload();
    return _auth.currentUser?.emailVerified ?? false;
  }

  // ─── Error mapping ──────────────────────────────────────────────────────

  String mapErrorToMessage(Object error) {
    if (error is FirebaseAuthException) {
      switch (error.code) {
        case 'email-already-in-use':
          return 'This email is already in use';
        case 'invalid-email':
          return 'Please enter a valid email address';
        case 'weak-password':
          return 'Password is too weak (at least 8 characters with an uppercase letter)';
        case 'user-not-found':
        case 'wrong-password':
        case 'invalid-credential':
          return 'Incorrect email or password';
        case 'user-disabled':
          return 'This account has been disabled';
        case 'too-many-requests':
          return 'Too many attempts, please try again later';
        case 'network-request-failed':
          return 'Please check your internet connection';
        case 'sign-in-cancelled':
          return 'Sign-in was cancelled';
        default:
          return error.message ?? 'An unexpected error occurred, please try again';
      }
    }
    return 'An unexpected error occurred, please try again';
  }
}