import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter/foundation.dart';
import 'dart:math';
import 'sms_monitor_service.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn(
    serverClientId: '777137635093-r29p1rk2gkgepfgfttgvve8ha3nh6ndg.apps.googleusercontent.com',
  );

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
          // Store guardians as a list so multiple guardians can be linked
          if (guardianName != null && guardianName.isNotEmpty) {
            userData['guardians'] = [
              {'name': guardianName, 'phone': guardianPhone ?? ''}
            ];
            userData['guardianName'] = guardianName; // keep for backward compat
          } else {
            userData['guardians'] = [];
          }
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

              // Update elder: add this guardian to the guardians list
              await elderDoc.reference.update({
                'guardians': FieldValue.arrayUnion([
                  {'id': user.uid, 'name': name, 'phone': phone}
                ]),
                // Keep guardianName as most-recent for backward compat
                'guardianName': name,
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

  // Sign in with Google
  Future<UserCredential?> signInWithGoogle() async {
    try {
      UserCredential result;

      if (kIsWeb) {
        // On Web, use Firebase Auth's native popup provider
        final GoogleAuthProvider googleProvider = GoogleAuthProvider();
        result = await _auth.signInWithPopup(googleProvider);
      } else {
        final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
        if (googleUser == null) return null; // User cancelled

        final GoogleSignInAuthentication googleAuth =
            await googleUser.authentication;

        final credential = GoogleAuthProvider.credential(
          accessToken: googleAuth.accessToken,
          idToken: googleAuth.idToken,
        );

        result = await _auth.signInWithCredential(credential);
      }

      final User? user = result.user;

      if (user != null) {
        // Check if user profile already exists in Firestore
        final doc = await _db.collection('users').doc(user.uid).get();
        if (!doc.exists) {
          // New Google user — create a profile with default 'elder' role
          const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
          final random = Random();
          final referralCode =
              'ES${List.generate(6, (index) => chars[random.nextInt(chars.length)]).join()}';

          await _db.collection('users').doc(user.uid).set({
            'uid': user.uid,
            'name': user.displayName ?? 'ElderShield User',
            'email': user.email ?? '',
            'phone': '',
            'role': 'elder',
            'referralCode': referralCode,
            'guardians': [],
            'createdAt': FieldValue.serverTimestamp(),
          });
        }
      }
      return result;
    } catch (e) {
      final errString = e.toString();

      // Native plugin missing
      if (errString.contains('MissingPluginException')) {
        throw 'Google Sign-In native plugin is not loaded yet. Please fully stop and restart your app (flutter run / rebuild).';
      }

      // Web popup cancelled by user
      if (errString.contains('popup_closed_by_user') ||
          errString.contains('popup-closed-by-user')) {
        return null; // User cancelled sign-in
      }

      // Handle Firebase Auth exceptions with clean messages
      if (e is FirebaseAuthException) {
        if (e.code == 'popup-closed-by-user') return null;
        throw e.message ?? 'Authentication failed (${e.code}).';
      }

      if (e is String) rethrow;

      if (e is Exception) {
        final msg = errString.replaceFirst('Exception: ', '');
        throw msg;
      }

      // Handle Dart Errors (AssertionError, TypeError, UnimplementedError) or Object instances
      if (errString.isNotEmpty && !errString.startsWith('Instance of')) {
        throw errString;
      }

      throw 'Google sign-in failed. Please try again.';
    }
  }

  // Sign out
  Future<void> signOut() async {
    try {
      await SmsMonitorService().onUserLogout();
    } catch (_) {}
    try {
      await _googleSignIn.signOut();
    } catch (_) {}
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

    final gName = guardianDoc.get('name') as String;
    final gPhone = guardianDoc.get('phone') as String;

    // Update elder: add this guardian to the guardians list (supports multiple)
    await elderDoc.reference.update({
      'guardians': FieldValue.arrayUnion([
        {'id': user.uid, 'name': gName, 'phone': gPhone}
      ]),
      // Keep guardianName as most-recent for backward compat
      'guardianName': gName,
    });
  }

  // Unlink a guardian from an elder
  Future<void> unlinkGuardian({
    required String elderUid,
    required String guardianUid,
  }) async {
    // 1. Clear monitored elder references on the guardian document
    final guardianDocRef = _db.collection('users').doc(guardianUid);
    final guardianDoc = await guardianDocRef.get();

    String? gPhone;
    String? gEmail;
    String? gName;

    if (guardianDoc.exists) {
      final gData = guardianDoc.data() as Map<String, dynamic>?;
      gPhone = gData?['phone'] as String?;
      gEmail = gData?['email'] as String?;
      gName = gData?['name'] as String?;

      try {
        await guardianDocRef.update({
          'monitoredElderId': FieldValue.delete(),
          'monitoredElderName': FieldValue.delete(),
          'monitoredElderPhone': FieldValue.delete(),
        });
      } catch (e) {
        debugPrint('Warning: Could not update guardian document ($e)');
      }
    }

    // 2. Remove guardian from elder document's guardians array
    final elderDocRef = _db.collection('users').doc(elderUid);
    final elderDoc = await elderDocRef.get();
    if (elderDoc.exists) {
      final data = elderDoc.data() as Map<String, dynamic>?;
      final rawList = data?['guardians'] as List? ?? [];
      final guardiansList = rawList
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();

      guardiansList.removeWhere((item) {
        final idMatch = item['id'] != null && item['id'] == guardianUid;
        final phoneMatch = gPhone != null && gPhone.isNotEmpty && item['phone'] == gPhone;
        final nameMatch = gName != null && gName.isNotEmpty && item['name'] == gName;
        return idMatch || phoneMatch || nameMatch;
      });

      final updates = <String, dynamic>{
        'guardians': guardiansList,
      };
      if (guardiansList.isEmpty) {
        updates['guardianName'] = FieldValue.delete();
      }
      await elderDocRef.update(updates);

      // 3. Clean up backend invite records if guardian_invites collection exists
      if (gEmail != null && gEmail.isNotEmpty) {
        try {
          final invites = await _db
              .collection('guardian_invites')
              .where('elder_uid', isEqualTo: elderUid)
              .where('guardian_email', isEqualTo: gEmail)
              .get();
          for (final inv in invites.docs) {
            await inv.reference.delete();
          }
        } catch (_) {}
      }
    }
  }
}

