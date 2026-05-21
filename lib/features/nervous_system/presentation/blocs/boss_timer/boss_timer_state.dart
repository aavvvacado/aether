import 'package:equatable/equatable.dart';

class BossTimerState extends Equatable {
  final Duration remainingTime;
  final double hpPercentage;

  const BossTimerState({
    required this.remainingTime,
    required this.hpPercentage,
  });

  factory BossTimerState.initial() {
    return const BossTimerState(
      remainingTime: Duration(minutes: 10),
      hpPercentage: 1.0,
    );
  }

  String get formattedTime {
    final int minutes = remainingTime.inMinutes;
    final int seconds = remainingTime.inSeconds % 60;
    final int tenths = (remainingTime.inMilliseconds % 1000) ~/ 100;
    
    final String minutesStr = minutes.toString().padLeft(2, '0');
    final String secondsStr = seconds.toString().padLeft(2, '0');
    
    return '$minutesStr:$secondsStr.$tenths';
  }

  @override
  List<Object?> get props => <Object?>[remainingTime, hpPercentage];
}
