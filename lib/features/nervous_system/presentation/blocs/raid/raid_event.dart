import 'package:equatable/equatable.dart';

abstract class RaidEvent extends Equatable {
  const RaidEvent();

  @override
  List<Object?> get props => <Object?>[];
}

class LoadRaidStatus extends RaidEvent {
  const LoadRaidStatus();
}

class RaidStatusUpdated extends RaidEvent {
  final int slotsFilled;
  final int maxSlots;

  const RaidStatusUpdated({
    required this.slotsFilled,
    required this.maxSlots,
  });

  @override
  List<Object?> get props => <Object?>[slotsFilled, maxSlots];
}

class JoinRaidRequested extends RaidEvent {
  final String userId;

  const JoinRaidRequested({required this.userId});

  @override
  List<Object?> get props => <Object?>[userId];
}
