import 'dart:typed_data';

import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';
import 'package:wsidappp/core/errors/failure.dart';
import 'package:wsidappp/features/profile/domain/repositories/profile_repository.dart';

@injectable
class UploadAvatarUseCase {
  const UploadAvatarUseCase(this._repository);

  final ProfileRepository _repository;

  Future<Either<Failure, String>> call(Uint8List bytes) =>
      _repository.uploadAvatar(bytes);
}
