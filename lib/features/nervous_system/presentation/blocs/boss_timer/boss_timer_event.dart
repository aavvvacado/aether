import 'package:equatable/equatable.dart';

abstract class BossTimerEvent extends Equatable {
  const BossTimerEvent();

  @override
  List<Object?> get props => <Object?>[];
}

class StartBossTimer extends BossTimerEvent {
  const StartBossTimer();
}

class TickBossTimer extends BossTimerEvent {
  final Duration remainingTime;
  final double hpPercentage;

  const TickBossTimer({
    required this.remainingTime,
    required this.hpPercentage,
  });

  @override
  List<Object?> get props => <Object?>[remainingTime, hpPercentage];
}

class StopBossTimer extends BossTimerEvent {
  const StopBossTimer();
}
