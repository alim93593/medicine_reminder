import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:medicine_reminder/core/error/failure.dart';
import 'package:medicine_reminder/core/usecases/usecase.dart';
import '../entities/compliance_entity.dart';
import '../repositories/compliance_repository.dart';

class GetComplianceByDateParams extends Equatable {
  final String userId;
  final DateTime date;

  const GetComplianceByDateParams({
    required this.userId,
    required this.date,
  });

  @override
  List<Object?> get props => [userId, date];
}

class GetComplianceByDateUseCase
    implements UseCase<List<ComplianceEntity>, GetComplianceByDateParams> {
  final ComplianceRepository repository;

  GetComplianceByDateUseCase(this.repository);

  @override
  Future<Either<Failure, List<ComplianceEntity>>> call(
    GetComplianceByDateParams params,
  ) {
    return repository.getComplianceByDate(
      userId: params.userId,
      date: params.date,
    );
  }
}
