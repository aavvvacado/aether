import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../raid_service.dart';
import 'raid_event.dart';
import 'raid_state.dart';

class RaidBloc extends Bloc<RaidEvent, RaidState> {
  final RaidService _raidService;
  final FirebaseFirestore _firestore;
  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>?
      _statusSubscription;

  RaidBloc({
    required RaidService raidService,
    required FirebaseFirestore firestore,
  })  : _raidService = raidService,
        _firestore = firestore,
        super(RaidState.initial()) {
    on<LoadRaidStatus>(_onLoadStatus);
    on<RaidStatusUpdated>(_onStatusUpdated);
    on<JoinRaidRequested>(_onJoinRequested);
  }

  void _onLoadStatus(LoadRaidStatus event, Emitter<RaidState> emit) {
    _statusSubscription?.cancel();

    final DocumentReference<Map<String, dynamic>> docRef =
        _firestore.collection('events').doc('dragon_raid');

    _statusSubscription = docRef
        .snapshots()
        .listen((DocumentSnapshot<Map<String, dynamic>> snapshot) {
      if (snapshot.exists) {
        final Map<String, dynamic>? data = snapshot.data();
        if (data != null) {
          final int slotsFilled = (data['slots_filled'] as num?)?.toInt() ?? 0;
          final int maxSlots = (data['max_slots'] as num?)?.toInt() ?? 15;
          add(RaidStatusUpdated(
            slotsFilled: slotsFilled,
            maxSlots: maxSlots,
          ));
        }
      }
    });
  }

  void _onStatusUpdated(RaidStatusUpdated event, Emitter<RaidState> emit) {
    emit(state.copyWith(
      slotsFilled: event.slotsFilled,
      maxSlots: event.maxSlots,
    ));
  }

  Future<void> _onJoinRequested(
      JoinRaidRequested event, Emitter<RaidState> emit) async {
    if (state.hasJoined || state.slotsFilled >= state.maxSlots) {
      return;
    }

    emit(state.copyWith(isJoining: true, errorMessage: null));

    final bool success = await _raidService.joinRaid(userId: event.userId);

    if (success) {
      emit(state.copyWith(
        isJoining: false,
        hasJoined: true,
      ));
    } else {
      emit(state.copyWith(
        isJoining: false,
        errorMessage: state.slotsFilled >= state.maxSlots
            ? 'Raid is full! 15/15 slots occupied.'
            : 'Failed to join the raid. Please try again.',
      ));
    }
  }

  @override
  Future<void> close() {
    _statusSubscription?.cancel();
    return super.close();
  }
}
