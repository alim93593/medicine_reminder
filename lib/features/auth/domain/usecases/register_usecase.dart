import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:medicine_reminder/core/error/failure.dart';
import 'package:medicine_reminder/core/usecases/usecase.dart';
import '../entities/user_entity.dart';
import '../repositories/auth_repository.dart';

class RegisterParams extends Equatable {
  final String email;
  final String password;
  final String name;
  final DateTime? dateOfBirth;

  const RegisterParams({
    required this.email,
    required this.password,
    required this.name,
    this.dateOfBirth,
  });

  @override
  List<Object?> get props => [email, password, name, dateOfBirth];
}

class RegisterUseCase extends UseCase<UserEntity, RegisterParams> {
  final AuthRepository repository;

  RegisterUseCase(this.repository);

  @override
  Future<Either<Failure, UserEntity>> call(RegisterParams params) {
    return repository.register(
      email: params.email,
      password: params.password,
      name: params.name,
      dateOfBirth: params.dateOfBirth,
    );
  }
}
