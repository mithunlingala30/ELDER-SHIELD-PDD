import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:math';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Get current user
  User? get currentUser => _auth.currentUser;

  // Auth state changes stream
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Sign up with email and password
  Future<UserCredential?> signUp({
    required String email,
    required String password,
    required String name,
    required String phone,
    required String role,
    String? guardianPhone,
    String? guardianName,
    String? elderReferralCode,
  }) async {
    try {
      UserCredential result = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      User? user = result.user;

      if (user != null) {
        String referralCode = '';
        Map<String, dynamic> userData = {
          'uid': user.uid,
          'name': name,
          'email': email,
          'phone': phone,
          'role': role,
          'createdAt': FieldValue.serverTimestamp(),
        };

        if (role == 'elder') {
          // Generate a unique 8-character referral code (ES + 6 random chars)
          const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
          final random = Random();
          referralCode = 'ES${List.generate(6, (index) => chars[random.nextInt(chars.length)]).join()}';
          userData['referralCode'] = referralCode;
          userData['guardianPhone'] = guardianPhone;
          userData['guardianName'] = guardianName;
        } else if (role == 'guardian') {
          if (elderReferralCode != null && elderReferralCode.isNotEmpty) {
            // Query only by referralCode to avoid needing a composite Firestore index
            final elderQuery = await _db
                .collection('users')
                .where('referralCode', isEqualTo: elderReferralCode.toUpperCase())
                .limit(1)
                .get();

            if (elderQuery.docs.isNotEmpty &&
                elderQuery.docs.first.get('role') == 'elder') {
              final elderDoc = elderQuery.docs.first;
              userData['monitoredElderId'] = elderDoc.id;
              userData['monitoredElderName'] = elderDoc.get('name');
              userData['monitoredElderPhone'] = elderDoc.get('phone');

              // Update elder to link to this guardian
              await elderDoc.reference.update({
                'guardianId': user.uid,
                'guardianName': name,
                'guardianPhone': phone,
              });
            } else {
              // Auth user created but code invalid — delete the orphaned auth account
              await user.delete();
              throw Exception('Invalid elder referral code. Please check the code and try again.');
            }
          }
        }

        // Create a user profile in Firestore
        await _db.collection('users').doc(user.uid).set(userData);
      }
      return result;
    } on FirebaseAuthException catch (e) {
      String message = 'An error occurred. Please try again.';
      if (e.code == 'email-already-in-use') {
        message = 'This email is already in use. Please use a different email or login.';
      } else if (e.code == 'weak-password') {
        message = 'The password is too weak.';
      } else if (e.code == 'invalid-email') {
        message = 'The email address is invalid.';
      }
      throw message;
    } catch (e) {
      // Re-throw intentional string messages directly
      if (e is String) rethrow;
      // Propagate meaningful Exception messages (e.g. 'Invalid elder referral code')
      if (e is Exception) {
        final msg = e.toString().replaceFirst('Exception: ', '');
        throw msg;
      }
      print(e.toString());
      throw 'An unexpected error occurred.';
    }
  }

  // Sign in with email and password
  Future<UserCredential?> signIn(String email, String password) async {
    try {
      return await _auth.signInWithEmailAndPassword(email: email, password: password);
    } on FirebaseAuthException catch (e) {
      String message = 'An error occurred. Please try again.';
      if (e.code == 'user-not-found') {
        message = 'No user found with this email.';
      } else if (e.code == 'wrong-password') {
        message = 'Incorrect password.';
      } else if (e.code == 'invalid-email') {
        message = 'The email address is invalid.';
      } else if (e.code == 'user-disabled') {
        message = 'This user account has been disabled.';
      }
      throw message;
    } catch (e) {
      if (e is String) rethrow;
      if (e is Exception) {
        final msg = e.toString().replaceFirst('Exception: ', '');
        throw msg;
      }
      print(e.toString());
      throw 'An unexpected error occurred.';
    }
  }

  // Sign out
  Future<void> signOut() async {
    await _auth.signOut();
  }

  // Get user profile
  Future<DocumentSnapshot> getUserProfile(String uid) async {
    return await _db.collection('users').doc(uid).get();
  }

  // Link an elder to a guardian using referral code
  Future<void> linkElder(String referralCode) async {
    final user = _auth.currentUser;
    if (user == null) throw Exception('User not logged in');

    final guardianDoc = await _db.collection('users').doc(user.uid).get();
    if (guardianDoc.get('role') != 'guardian') {
      throw Exception('Only guardians can link elders');
    }

    // Query only by referralCode to avoid a composite index requirement
    final elderQuery = await _db
        .collection('users')
        .where('referralCode', isEqualTo: referralCode.toUpperCase())
        .limit(1)
        .get();

    if (elderQuery.docs.isEmpty || elderQuery.docs.first.get('role') != 'elder') {
      throw Exception('Invalid referral code');
    }

    final elderDoc = elderQuery.docs.first;

    // Update guardian
    await guardianDoc.reference.update({
      'monitoredElderId': elderDoc.id,
      'monitoredElderName': elderDoc.get('name'),
      'monitoredElderPhone': elderDoc.get('phone'),
    });

    // Update elder
    await elderDoc.reference.update({
      'guardianId': user.uid,
      'guardianName': guardianDoc.get('name'),
      'guardianPhone': guardianDoc.get('phone'),
    });
  }
}
