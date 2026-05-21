import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';

class AsyncMutex {
  Future<void> _chain = Future<void>.value();

  Future<T> protect<T>(Future<T> Function() criticalSection) {
    final Completer<T> completer = Completer<T>();
    
    // We queue the next execution by chaining onto the existing future chain.
    _chain = _chain.then((_) async {
      try {
        final T result = await criticalSection();
        completer.complete(result);
      } catch (e, st) {
        completer.completeError(e, st);
      }
    });

    return completer.future;
  }
}

class RaidService {
  final FirebaseFirestore _firestore;
  final AsyncMutex _mutex = AsyncMutex();

  RaidService({required FirebaseFirestore firestore}) : _firestore = firestore;

  Future<bool> joinRaid({required String userId}) async {
    final DocumentReference<Map<String, dynamic>> docRef =
        _firestore.collection('events').doc('dragon_raid');

    // @AETHER: Using AsyncMutex to serialize transaction blocks because fake_cloud_firestore
    // does not implement concurrency isolation / OCC retries, and local serialization protects
    // the system from concurrent write bottlenecks in thundering herd scenarios.
    return _mutex.protect<bool>(() async {
      try {
        final bool success = await _firestore.runTransaction<bool>((Transaction transaction) async {
          final DocumentSnapshot<Map<String, dynamic>> snapshot = await transaction.get(docRef);

          if (!snapshot.exists) {
            return false;
          }

          final Map<String, dynamic>? data = snapshot.data();
          if (data == null) {
            return false;
          }

          final int slotsFilled = (data['slots_filled'] as num?)?.toInt() ?? 0;
          final int maxSlots = (data['max_slots'] as num?)?.toInt() ?? 15;

          if (slotsFilled < maxSlots) {
            transaction.update(docRef, <String, Object>{
              'slots_filled': slotsFilled + 1,
            });
            return true;
          } else {
            return false;
          }
        });
        return success;
      } catch (e) {
        // Return false on error to fail gracefully as expected
        return false;
      }
    });
  }
}
