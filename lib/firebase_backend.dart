import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'starter_tones.dart';
import 'tone.dart';

abstract interface class AuthService {
  Stream<String?> authStateChanges();
  Future<void> signIn(String email, String password);
  Future<void> register(String email, String password);
  Future<void> signOut();
}

class FirebaseAuthService implements AuthService {
  FirebaseAuthService(this._auth);

  final FirebaseAuth _auth;

  @override
  Stream<String?> authStateChanges() =>
      _auth.authStateChanges().map((user) => user?.uid);

  @override
  Future<void> signIn(String email, String password) async {
    await _auth.signInWithEmailAndPassword(email: email, password: password);
  }

  @override
  Future<void> register(String email, String password) async {
    await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  @override
  Future<void> signOut() => _auth.signOut();
}

class FirestoreToneStore implements ToneStore {
  FirestoreToneStore(FirebaseFirestore firestore, this._userId)
    : _firestore = firestore,
      _tones = firestore.collection('tones');

  final FirebaseFirestore _firestore;
  final CollectionReference<Map<String, dynamic>> _tones;
  final String _userId;

  @override
  Future<void> initializeStarterTones() {
    final marker = _firestore.collection('starterToneLibraries').doc(_userId);
    return _firestore.runTransaction<void>((transaction) async {
      // The marker survives deletion of any or all of the starter tones.
      if ((await transaction.get(marker)).exists) return;

      for (final tone in starterTones) {
        transaction.set(_tones.doc(), {...tone.toMap(), 'userId': _userId});
      }
      transaction.set(marker, {'initializedAt': FieldValue.serverTimestamp()});
    });
  }

  @override
  Stream<List<Tone>> watchTones() {
    return _tones.where('userId', isEqualTo: _userId).snapshots().map((
      snapshot,
    ) {
      final tones = snapshot.docs
          .map((doc) => Tone.fromMap(doc.id, doc.data()))
          .toList();
      tones.sort(
        (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
      );
      return tones;
    });
  }

  @override
  Future<void> save(Tone tone) {
    final id = tone.id;
    if (id == null) {
      return _tones.doc().set({...tone.toMap(), 'userId': _userId});
    }
    return _tones.doc(id).update(tone.toMap());
  }

  @override
  Future<void> delete(String id) => _tones.doc(id).delete();
}
