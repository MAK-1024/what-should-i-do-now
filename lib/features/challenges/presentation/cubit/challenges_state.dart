import 'package:equatable/equatable.dart';
import 'package:wsidappp/features/challenges/domain/entities/challenge.dart';

sealed class ChallengesState extends Equatable {
  const ChallengesState();

  @override
  List<Object?> get props => const <Object?>[];
}

final class ChallengesInitial extends ChallengesState {
  const ChallengesInitial();
}

final class ChallengesLoading extends ChallengesState {
  const ChallengesLoading();
}

final class ChallengesUnauthenticated extends ChallengesState {
  const ChallengesUnauthenticated();
}

final class ChallengesLoaded extends ChallengesState {
  const ChallengesLoaded({
    required this.challenges,
    this.isBusy = false,
    this.actionErrorMessage,
    this.actionSuccessMessage,
  });

  final List<Challenge> challenges;
  final bool isBusy;
  final String? actionErrorMessage;
  final String? actionSuccessMessage;

  ChallengesLoaded copyWith({
    List<Challenge>? challenges,
    bool? isBusy,
    String? actionErrorMessage,
    String? actionSuccessMessage,
    bool clearActionMessages = false,
  }) {
    return ChallengesLoaded(
      challenges: challenges ?? this.challenges,
      isBusy: isBusy ?? this.isBusy,
      actionErrorMessage:
          clearActionMessages ? null : actionErrorMessage,
      actionSuccessMessage:
          clearActionMessages ? null : actionSuccessMessage,
    );
  }

  @override
  List<Object?> get props => <Object?>[
        challenges,
        isBusy,
        actionErrorMessage,
        actionSuccessMessage,
      ];
}

final class ChallengesError extends ChallengesState {
  const ChallengesError(this.message);

  final String message;

  @override
  List<Object?> get props => <Object?>[message];
}
