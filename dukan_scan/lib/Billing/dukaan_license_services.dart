import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class DirectLicenseService {
  DirectLicenseService({FirebaseFirestore? firestore, FirebaseAuth? auth})
    : _firestore = firestore ?? FirebaseFirestore.instance,
      _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  Future<String> redeemCode(String rawCode) async {
    final code = rawCode.trim().toUpperCase();
    final uid = _auth.currentUser?.uid;

    if (uid == null) return 'Pehle login/signup karein.';
    if (code.isEmpty) return 'Activation code enter karein.';

    final licenseRef = _firestore.collection('licenses').doc(code);
    final userRef = _firestore.collection('users').doc(uid);

    try {
      await _firestore.runTransaction((tx) async {
        final snap = await tx.get(licenseRef);
        if (!snap.exists) {
          throw StateError('Invalid activation code.');
        }

        final data = snap.data()!;
        final used = data['used'] == true;
        final usedBy = data['usedBy'] as String?;

        if (used && usedBy != uid) {
          throw StateError(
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

      return 'DukaanScan Pro unlock ho gaya.';
    } on StateError catch (e) {
      return e.message;
    } catch (_) {
      return 'Code verify nahi ho saka. Internet check karein.';
    }
  }
}
