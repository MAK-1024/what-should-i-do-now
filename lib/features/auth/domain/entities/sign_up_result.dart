import 'package:equatable/equatable.dart';
import 'package:wsidappp/features/auth/domain/entities/user_profile.dart';

/// Result of a sign-up request, indicating whether 6-digit email OTP
/// verification is required before an active session is established.
class SignUpResult extends Equatable {
  const SignUpResult({
    required this.email,
    required this.needsEmailVerification,
    this.profile,
  });

  final String email;
  final bool needsEmailVerification;
  final UserProfile? profile;

  @override
  List<Object?> get props => <Object?>[email, needsEmailVerification, profile];
}
