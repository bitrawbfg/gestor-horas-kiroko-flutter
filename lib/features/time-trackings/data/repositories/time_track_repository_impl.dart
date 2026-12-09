import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:gestor_horas/core/error/failure.dart';
import 'package:gestor_horas/core/usecases/repository_exceptions_handler.dart';
import 'package:gestor_horas/features/time-trackings/data/datasources/time_track_local_data_source.dart';
import 'package:gestor_horas/features/time-trackings/data/models/time_track_model.dart';
import 'package:gestor_horas/features/time-trackings/domain/entities/time_track_entity.dart';
import 'package:gestor_horas/features/time-trackings/domain/repositories/time_track_repository.dart';

class TimeTrackRepositoryImpl implements TimeTrackRepository {
  final TimeTrackLocalDataSource dataSource;
  final DateTime Function() now;

  TimeTrackRepositoryImpl({required this.dataSource, DateTime Function()? now})
    : now = now ?? DateTime.now;

  @override
  Future<Either<Failure, void>> startTracking(int employeeId) async {
    TimeTrackEntity startTimeTrack = TimeTrackEntity(idEmployee: employeeId, startTime: now());

    return await RepositoryExceptionsHandler.execute(() async {
      await dataSource.insertTimeTrack(startTimeTrack);
    });
  }

  @override
  Future<Either<Failure, void>> stopTracking(int employeeId) async {
    return await RepositoryExceptionsHandler.execute(() async {
      TimeTrackModel openTimeTrack = await dataSource.getOpenTracking(employeeId);

      DateTime finishTime = now();

      if (!DateUtils.isSameDay(openTimeTrack.startTime, finishTime)) {
        DateTime finishFirstDay = DateUtils.addDaysToDate(
          DateUtils.dateOnly(openTimeTrack.startTime),
          1,
        );

        TimeTrackEntity secondTimeTrack = TimeTrackEntity(
          idEmployee: employeeId,
          startTime: finishFirstDay,
          finishTime: finishTime,
        );

        await dataSource.stopTimeTrack(
          openTimeTrack.toEntity().copyWith(finishTime: finishFirstDay),
          secondTimeTrack: secondTimeTrack,
        );
      } else {
        await dataSource.stopTimeTrack(openTimeTrack.toEntity().copyWith(finishTime: finishTime));
      }
    });
  }

  @override
  Future<Either<Failure, int>> insertTimeTrack(TimeTrackEntity timeTrack) async {
    return await RepositoryExceptionsHandler.execute(() async => await dataSource.insertTimeTrack(timeTrack));
  }

  @override
  Future<Either<Failure, void>> updateTimeTrack(TimeTrackEntity timeTrack) async {
    return await RepositoryExceptionsHandler.execute(() => dataSource.updateTimeTrack(timeTrack));
  }

  @override
  Future<Either<Failure, void>> deleteTimeTrack(TimeTrackEntity timeTrack) async {
    return await RepositoryExceptionsHandler.execute(() => dataSource.deleteTimeTrack(timeTrack));
  }

  @override
  Future<Either<Failure, List<TimeTrackEntity>>> getTimeTrackingsByDateRange(
    DateTime startAt,
    DateTime endAt,
  ) async {
    Either<Failure, List<TimeTrackModel>> either = await RepositoryExceptionsHandler.execute(
      () => dataSource.getTimeTrackingsByDateRange(startAt, endAt),
    );

    return either.map(
      (timeTrackList) => timeTrackList.map((timeTrack) => timeTrack.toEntity()).toList(),
    );
  }

  @override
  Future<Either<Failure, List<TimeTrackEntity>>> getOpenTrackings() async {
    Either<Failure, List<TimeTrackModel>> either = await RepositoryExceptionsHandler.execute(
      () => dataSource.getOpenTrackings(),
    );

    return either.map(
      (timeTrackList) => timeTrackList.map((timeTrack) => timeTrack.toEntity()).toList(),
    );
  }

  @override
  Future<Either<Failure, TimeTrackEntity>> getOpenTracking(int employeeId) async {
    Either<Failure, TimeTrackModel> either = await RepositoryExceptionsHandler.execute(
      () => dataSource.getOpenTracking(employeeId),
    );

    return either.map((timeTrack) => timeTrack.toEntity());
  }
}
