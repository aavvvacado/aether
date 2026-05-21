import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'boss_timer_event.dart';
import 'boss_timer_state.dart';

class BossTimerBloc extends Bloc<BossTimerEvent, BossTimerState> {
  StreamSubscription<int>? _timerSubscription;

  BossTimerBloc() : super(BossTimerState.initial()) {
    on<StartBossTimer>(_onStart);
    on<TickBossTimer>(_onTick);
    on<StopBossTimer>(_onStop);
  }

  void _onStart(StartBossTimer event, Emitter<BossTimerState> emit) {
    _timerSubscription?.cancel();
    
    // We tick every 100ms.
    final Stream<int> tickStream = Stream<int>.periodic(
      const Duration(milliseconds: 100),
      (int x) => x,
    );

    _timerSubscription = tickStream.listen((int tickCount) {
      final Duration elapsed = Duration(milliseconds: tickCount * 100);
      const Duration totalDuration = Duration(minutes: 10);
      final Duration remaining = totalDuration - elapsed;

      if (remaining <= Duration.zero) {
        add(const TickBossTimer(
          remainingTime: Duration.zero,
          hpPercentage: 0.0,
        ));
        add(const StopBossTimer());
      } else {
        // HP decays from 1.0 down to 0.0 proportionally to time
        final double hp = remaining.inMilliseconds / totalDuration.inMilliseconds;
        add(TickBossTimer(
          remainingTime: remaining,
          hpPercentage: hp,
        ));
      }
    });
  }

  void _onTick(TickBossTimer event, Emitter<BossTimerState> emit) {
    emit(BossTimerState(
      remainingTime: event.remainingTime,
      hpPercentage: event.hpPercentage,
    ));
  }

  void _onStop(StopBossTimer event, Emitter<BossTimerState> emit) {
    _timerSubscription?.cancel();
    _timerSubscription = null;
  }

  @override
  Future<void> close() {
    _timerSubscription?.cancel();
    return super.close();
  }
}
