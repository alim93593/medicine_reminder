import 'package:dartz/dartz.dart';
import 'package:medicine_reminder/core/error/failure.dart';
import 'package:medicine_reminder/core/usecases/usecase.dart';
import '../entities/user_entity.dart';
import '../repositories/auth_repository.dart';

class CheckAuthUseCase extends UseCase<UserEntity?, NoParams> {
  final AuthRepository repository;

  CheckAuthUseCase(this.repository);

  @override
  Future<Either<Failure, UserEntity?>> call(NoParams params) {
    return repository.getCurrentUser();
  }
}
