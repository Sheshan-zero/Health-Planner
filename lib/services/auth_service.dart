import 'package:firebase_auth/firebase_auth.dart';
import 'package:health_planner/models/user_profile.dart';
import 'package:health_planner/services/firestore_user_service.dart';

class AuthService {
  AuthService._internal();

  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;

  final FirebaseAuth _auth = FirebaseAuth.instance;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  Future<UserCredential> signUpWithEmail({
    required String fullName,
    required String email,
    required String password,
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );

    final user = credential.user;
    if (user == null) {
      throw FirebaseAuthException(
        code: 'user-null',
        message: 'User was not returned by FirebaseAuth.',
      );
    }

    final profile = UserProfile(
      uid: user.uid,
      fullName: fullName,
      email: email,
      onboardingCompleted: false,
    );

    await FirestoreUserService().createUserProfile(profile);

    return credential;
  }

  Future<UserCredential> signInWithEmail({
    required String email,
    required String password,
  }) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    return credential;
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }
}
