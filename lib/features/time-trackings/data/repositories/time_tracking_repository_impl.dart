import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:gestor_horas/core/error/exceptions.dart';
import 'package:gestor_horas/core/error/failure.dart';
import 'package:gestor_horas/features/time-trackings/data/datasources/time_tracking_local_data_source.dart';
import 'package:gestor_horas/features/time-trackings/data/models/time_track_model.dart';
import 'package:gestor_horas/features/time-trackings/domain/entities/time_track_entity.dart';
import 'package:gestor_horas/features/time-trackings/domain/repositories/time_tracking_repository.dart';
import 'package:logger/logger.dart';
import 'package:sqflite/sqflite.dart';

class TimeTrackingRepositoryImpl implements TimeTrackingRepository {
  final logger = Logger();
  final TimeTrackingLocalDataSource localDataSource;
  final DateTime Function() now;

  TimeTrackingRepositoryImpl({required this.localDataSource, DateTime Function()? now})
    : now = now ?? DateTime.now;

  Future<Either<Failure, T>> _execute<T>(Future<T> Function() operation) async {
    try {
      final result = await operation();

      return Right(result);
    } on DatabaseException catch (exception, stackTrace) {
      return _handleDatabaseException(exception, stackTrace);
    } on NoObjectsModifiedException catch (exception, stackTrace) {
      return _handleExceptionWithMessage(
        exception.message,
        exception,
        stackTrace,
        failure: (message) => NoObjectsModifiedFailure(message),
      );
    } on UnexpectedOpenTimeTrackValueException catch (exception, stackTrace) {
      return _handleExceptionWithMessage(
        exception.message,
        exception,
        stackTrace,
        failure: (message) => UnexpectedOpenTimeTrackValueFailure(message),
      );
    } on ObjectNotFoundByIdException catch (exception, stackTrace) {
      return _handleExceptionWithMessage(
        exception.message,
        exception,
        stackTrace,
        failure: (message) => NoObjectsFoundFailure(message),
      );
    } catch (exception, stackTrace) {
      return _handleExceptionWithMessage(
        'Ha ocurrido un error inesperado',
        exception,
        stackTrace,
        failure: (message) => UnexpectedFailure(message),
      );
    }
  }

  @override
  Future<Either<Failure, void>> startTracking(int employeeId) async {
    TimeTrackEntity startTimeTrack = TimeTrackEntity(idEmployee: employeeId, startTime: now());

    return _execute(() async {
      await localDataSource.insertTimeTrack(startTimeTrack);
    });
  }

  @override
  Future<Either<Failure, void>> stopTracking(int employeeId) {
    return _execute(() async {
      TimeTrackModel openTimeTrack = await localDataSource.getOpenTracking(employeeId);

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

        localDataSource.stopTimeTrack(
          openTimeTrack.toEntity().copyWith(finishTime: finishFirstDay),
          secondTimeTrack: secondTimeTrack,
        );
      } else {
        localDataSource.stopTimeTrack(openTimeTrack.toEntity().copyWith(finishTime: finishTime));
      }
    });
  }

  @override
  Future<Either<Failure, int>> insertTimeTrack(TimeTrackEntity timeTrack) async {
    return await _execute(() async => await localDataSource.insertTimeTrack(timeTrack));
  }

  @override
  Future<Either<Failure, void>> updateTimeTrack(TimeTrackEntity timeTrack) async {
    return await _execute(() => localDataSource.updateTimeTrack(timeTrack));
  }

  @override
  Future<Either<Failure, void>> deleteTimeTrack(TimeTrackEntity timeTrack) async {
    return await _execute(() => localDataSource.deleteTimeTrack(timeTrack));
  }

  @override
  Future<Either<Failure, List<TimeTrackEntity>>> getTimeTrackingsByDateRange(
    DateTime startAt,
    DateTime endAt,
  ) async {
    Either<Failure, List<TimeTrackModel>> either = await _execute(
      () => localDataSource.getTimeTrackingsByDateRange(startAt, endAt),
    );

    return either.map(
      (timeTrackList) => timeTrackList.map((timeTrack) => timeTrack.toEntity()).toList(),
    );
  }

  @override
  Future<Either<Failure, List<TimeTrackEntity>>> getOpenTrackings() async {
    Either<Failure, List<TimeTrackModel>> either = await _execute(
      () => localDataSource.getOpenTrackings(),
    );

    return either.map(
      (timeTrackList) => timeTrackList.map((timeTrack) => timeTrack.toEntity()).toList(),
    );
  }

  @override
  Future<Either<Failure, TimeTrackEntity>> getOpenTracking(int employeeId) async {
    Either<Failure, TimeTrackModel> either = await _execute(
      () => localDataSource.getOpenTracking(employeeId),
    );

    return either.map((timeTrack) => timeTrack.toEntity());
  }

  //#region Exception Handling
  Left<Failure, T> _handleExceptionWithMessage<T>(
    String message,
    Object exception,
    StackTrace stackTrace, {
    required Failure Function(String message) failure,
  }) {
    logger.e(message, error: exception, stackTrace: stackTrace);

    return Left<Failure, T>(failure(message));
  }

  Left<Failure, T> _handleDatabaseException<T>(DatabaseException exception, StackTrace stackTrace) {
    logger.e(exception.toString(), error: exception, stackTrace: stackTrace);

    return Left<Failure, T>(DatabaseFailure(exception.toString()));
  }
  //#endregion
}
