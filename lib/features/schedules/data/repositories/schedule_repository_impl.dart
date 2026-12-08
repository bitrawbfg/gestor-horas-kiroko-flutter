import 'package:dartz/dartz.dart';
import 'package:gestor_horas/core/error/failure.dart';
import 'package:gestor_horas/core/usecases/repository_exceptions_handler.dart';
import 'package:gestor_horas/features/schedules/data/datasources/schedule_local_data_source.dart';
import 'package:gestor_horas/features/schedules/data/models/schedule_model.dart';
import 'package:gestor_horas/features/schedules/domain/entities/schedule_entity.dart';
import 'package:gestor_horas/features/schedules/domain/repositories/schedule_repository.dart';

class ScheduleRepositoryImpl implements ScheduleRepository {
  final ScheduleLocalDataSource dataSource;

  ScheduleRepositoryImpl({required this.dataSource});

  @override
  Future<Either<Failure, List<ScheduleEntity>>> getSchedules() async {
    Either<Failure, List<ScheduleModel>> either = await RepositoryExceptionsHandler.execute(
      () => dataSource.getSchedules(),
    );

    return either.map(
      (scheduleList) => scheduleList.map((schedule) => schedule.toEntity()).toList(),
    );
  }

  @override
  Future<Either<Failure, List<ScheduleEntity>>> getAllSchedulesByEmployee(int employeeId) async {
    Either<Failure, List<ScheduleModel>> either = await RepositoryExceptionsHandler.execute(
      () => dataSource.getAllSchedulesByEmployee(employeeId),
    );

    return either.map(
      (scheduleList) => scheduleList.map((schedule) => schedule.toEntity()).toList(),
    );
  }

  @override
  Future<Either<Failure, ScheduleEntity>> getScheduleById(int id) async {
    Either<Failure, ScheduleModel> either = await RepositoryExceptionsHandler.execute(
      () => dataSource.getScheduleById(id),
    );

    return either.map((schedule) => schedule.toEntity());
  }

  @override
  Future<Either<Failure, int>> insertSchedule(ScheduleEntity schedule) async {
    return await RepositoryExceptionsHandler.execute(() => dataSource.insertSchedule(schedule));
  }

  @override
  Future<Either<Failure, void>> updateSchedule(ScheduleEntity schedule) async {
    return await RepositoryExceptionsHandler.execute(() => dataSource.updateSchedule(schedule));
  }

  @override
  Future<Either<Failure, void>> deleteSchedule(ScheduleEntity schedule) async {
    return await RepositoryExceptionsHandler.execute(() => dataSource.deleteSchedule(schedule));
  }
}
