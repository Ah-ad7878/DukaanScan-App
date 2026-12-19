import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class LicenseRedeemResult {
  const LicenseRedeemResult({required this.ok, required this.message});

  final bool ok;
  final String message;
}

class DirectLicenseService {
  DirectLicenseService({FirebaseFirestore? firestore, FirebaseAuth? auth})
    : _firestore = firestore ?? FirebaseFirestore.instance,
      _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  Future<LicenseRedeemResult> redeemCode(String rawCode) async {
    final code = rawCode.trim().toUpperCase();
    final uid = _auth.currentUser?.uid;

    if (uid == null) {
      return const LicenseRedeemResult(
        ok: false,
        message: 'Pehle login/signup karein.',
      );
    }
    if (code.isEmpty) {
      return const LicenseRedeemResult(
        ok: false,
        message: 'Activation code enter karein.',
      );
    }

    final licenseRef = _firestore.collection('licenses').doc(code);
    final userRef = _firestore.collection('users').doc(uid);

    try {
      var alreadyUnlockedBySelf = false;

      await _firestore.runTransaction((tx) async {
        final snap = await tx.get(licenseRef);
        if (!snap.exists) {
          throw const _LicenseError('Invalid activation code.');
        }

        final data = snap.data()!;
        if (data['active'] == false) {
          throw const _LicenseError('Yeh code inactive/disabled hai.');
        }

        final used = data['used'] == true;
        final usedBy = data['usedBy'] as String?;

        if (used && usedBy == uid) {
          alreadyUnlockedBySelf = true;
          tx.set(userRef, {
            'isPro': true,
            'proSource': 'direct_license',
            'licenseCode': code,
            'proUpdatedAt': FieldValue.serverTimestamp(),
          }, SetOptions(merge: true));
          return;
        }

        if (used && usedBy != uid) {
          throw const _LicenseError(
            'Yeh code pehle hi kisi aur account par use ho chuka hai.',
          );
        }

        tx.update(licenseRef, {
          'used': true,
          'usedBy': uid,
          'usedAt': FieldValue.serverTimestamp(),
        });

        tx.set(userRef, {
          'isPro': true,
          'proSource': 'direct_license',
          'licenseCode': code,
          'proUpdatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
      });

      return LicenseRedeemResult(
        ok: true,
        message: alreadyUnlockedBySelf
            ? 'DukaanScan Pro pehle se active hai.'
            : 'DukaanScan Pro unlock ho gaya.',
      );
    } on _LicenseError catch (e) {
      return LicenseRedeemResult(ok: false, message: e.message);
    } on FirebaseException catch (e) {
      if (e.code == 'permission-denied') {
        return const LicenseRedeemResult(
          ok: false,
          message: 'Firestore rules ki wajah se code redeem nahi ho saka.',
        );
      }
      return const LicenseRedeemResult(
        ok: false,
        message: 'Code verify nahi ho saka. Internet check karein.',
      );
    } catch (_) {
      return const LicenseRedeemResult(
        ok: false,
        message: 'Code verify nahi ho saka. Internet check karein.',
      );
    }
  }
}

class _LicenseError implements Exception {
  const _LicenseError(this.message);
  final String message;
}
