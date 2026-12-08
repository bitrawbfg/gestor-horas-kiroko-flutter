import 'package:dartz/dartz.dart';
import 'package:gestor_horas/core/error/failure.dart';
import 'package:gestor_horas/features/schedules/domain/entities/schedule_entity.dart';

abstract class ScheduleRepository {
  Future<Either<Failure, ScheduleEntity>> getScheduleById(int id);
  Future<Either<Failure, List<ScheduleEntity>>> getSchedules();
  Future<Either<Failure, List<ScheduleEntity>>> getAllSchedulesByEmployee(int employeeId);

  Future<Either<Failure, int>> insertSchedule(ScheduleEntity schedule);
  Future<Either<Failure, void>> updateSchedule(ScheduleEntity schedule);
  Future<Either<Failure, void>> deleteSchedule(ScheduleEntity schedule);
}