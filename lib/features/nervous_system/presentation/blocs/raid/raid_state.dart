import 'package:equatable/equatable.dart';

class RaidState extends Equatable {
  final int slotsFilled;
  final int maxSlots;
  final bool isJoining;
  final bool hasJoined;
  final String? errorMessage;

  const RaidState({
    required this.slotsFilled,
    required this.maxSlots,
    required this.isJoining,
    required this.hasJoined,
    this.errorMessage,
  });

  factory RaidState.initial() {
    return const RaidState(
      slotsFilled: 0,
      maxSlots: 15,
      isJoining: false,
      hasJoined: false,
    );
  }

  RaidState copyWith({
    int? slotsFilled,
    int? maxSlots,
    bool? isJoining,
    bool? hasJoined,
    String? errorMessage,
  }) {
    return RaidState(
      slotsFilled: slotsFilled ?? this.slotsFilled,
      maxSlots: maxSlots ?? this.maxSlots,
      isJoining: isJoining ?? this.isJoining,
      hasJoined: hasJoined ?? this.hasJoined,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => <Object?>[
        slotsFilled,
        maxSlots,
        isJoining,
        hasJoined,
        errorMessage,
      ];
}
