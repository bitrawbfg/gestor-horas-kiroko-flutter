import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gestor_horas/core/error/exceptions.dart';
import 'package:gestor_horas/core/error/failure.dart';
import 'package:gestor_horas/features/time-trackings/data/datasources/time_tracking_local_data_source.dart';
import 'package:gestor_horas/features/time-trackings/data/models/time_track_model.dart';
import 'package:gestor_horas/features/time-trackings/data/repositories/time_tracking_repository_impl.dart';
import 'package:gestor_horas/features/time-trackings/domain/entities/time_track_entity.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sqflite/sqflite.dart';

class MockTimeTrackingLocalDataSource extends Mock implements TimeTrackingLocalDataSource {}

class MockDatabaseException extends Mock implements DatabaseException {}

void main() {
  late MockTimeTrackingLocalDataSource mockDataSource;
  late TimeTrackingRepositoryImpl repository;

  final expectedDate = DateTime(2026, 11, 19, 10);

  setUpAll(() {
    registerFallbackValue(TimeTrackEntity(idEmployee: 1, startTime: expectedDate));
  });

  setUp(() {
    mockDataSource = MockTimeTrackingLocalDataSource();
    repository = TimeTrackingRepositoryImpl(
      localDataSource: mockDataSource,
      now: () => expectedDate,
    );
  });

  group('Start Time Tracking', () {
    test('Start valid time tracking', () async {
      int expectedId = 1;
      int employeeId = 2;

      when(
        () => mockDataSource.insertTimeTrack(any<TimeTrackEntity>()),
      ).thenAnswer((_) async => expectedId);

      Either<Failure, void> eitherValue = await repository.startTracking(employeeId);

      expect(eitherValue.isRight(), true);

      final capturedValue = verify(
        () => mockDataSource.insertTimeTrack(captureAny<TimeTrackEntity>()),
      ).captured;
      TimeTrackEntity timeTrack = capturedValue.single;

      expect(timeTrack.id, isNull);
      expect(timeTrack.idEmployee, employeeId);
      expect(timeTrack.startTime, expectedDate);
      expect(timeTrack.finishTime, isNull);
    });

    test('Throw Database Exception', () async {
      when(
        () => mockDataSource.insertTimeTrack(any<TimeTrackEntity>()),
      ).thenAnswer((_) async => throw MockDatabaseException());

      Either<Failure, void> eitherObtained = await repository.startTracking(1);
      expect(eitherObtained.isLeft(), true);
      eitherObtained.fold((failure) {
        expect(failure, isA<DatabaseFailure>());
      }, (value) {});
    });

    test('Throw Unexpected Exception', () async {
      when(
        () => mockDataSource.insertTimeTrack(any<TimeTrackEntity>()),
      ).thenAnswer((_) async => throw Exception());

      Either<Failure, void> eitherObtained = await repository.startTracking(1);
      expect(eitherObtained.isLeft(), true);
      eitherObtained.fold((failure) {
        expect(failure, isA<UnexpectedFailure>());
      }, (value) {});
    });
  });

  group('Stop Time Tracking', () {
    test('Stop time tracking on different days', () async {
      int employeeId = 1;
      DateTime startTime = DateUtils.addDaysToDate(expectedDate.copyWith(), -1);
      TimeTrackModel timeTrackOpen = TimeTrackModel(
        id: 1,
        idEmployee: employeeId,
        startTime: startTime,
      );

      when(() => mockDataSource.getOpenTracking(any<int>())).thenAnswer((_) async => timeTrackOpen);
      when(
        () => mockDataSource.stopTimeTrack(
          any<TimeTrackEntity>(),
          secondTimeTrack: any<TimeTrackEntity>(named: 'secondTimeTrack'),
        ),
      ).thenAnswer((_) async {});

      Either<Failure, void> either = await repository.stopTracking(employeeId);
      expect(either.isRight(), true);

      final capturedValues = verify(
        () => mockDataSource.stopTimeTrack(
          captureAny(),
          secondTimeTrack: captureAny(named: 'secondTimeTrack'),
        ),
      ).captured;

      TimeTrackEntity firstTimeTrack = capturedValues.first as TimeTrackEntity;
      TimeTrackEntity secondTimeTrack = capturedValues.last as TimeTrackEntity;
      DateTime expectedTimeAtMidnight = DateUtils.addDaysToDate(DateUtils.dateOnly(startTime), 1);

      expect(firstTimeTrack.id, timeTrackOpen.id);
      expect(firstTimeTrack.startTime, startTime);
      expect(firstTimeTrack.idEmployee, employeeId);
      expect(firstTimeTrack.finishTime, expectedTimeAtMidnight);
      expect(secondTimeTrack.idEmployee, employeeId);
      expect(secondTimeTrack.startTime, expectedTimeAtMidnight);
      expect(secondTimeTrack.finishTime, expectedDate);
    });

    test('Stop time tracking at same day', () async {
      int employeeId = 1;
      DateTime startTime = expectedDate.copyWith(hour: 15);
      TimeTrackModel timeTrackOpen = TimeTrackModel(
        id: 1,
        idEmployee: employeeId,
        startTime: startTime,
      );

      when(() => mockDataSource.getOpenTracking(any<int>())).thenAnswer((_) async => timeTrackOpen);
      when(() => mockDataSource.stopTimeTrack(any<TimeTrackEntity>())).thenAnswer((_) async {});

      Either<Failure, void> either = await repository.stopTracking(employeeId);
      expect(either.isRight(), true);

      verifyNever(() => mockDataSource.updateTimeTrack(captureAny()));
      verifyNever(() => mockDataSource.insertTimeTrack(captureAny()));
      final capturedValues = verify(() => mockDataSource.stopTimeTrack(captureAny())).captured;

      TimeTrackEntity firstTimeTrack = capturedValues.single as TimeTrackEntity;

      expect(capturedValues.length, 1);
      expect(firstTimeTrack.id, timeTrackOpen.id);
      expect(firstTimeTrack.startTime, startTime);
      expect(firstTimeTrack.idEmployee, employeeId);
      expect(firstTimeTrack.finishTime, expectedDate);
    });

    test('Throw Database Exception', () async {
      int employeeId = 1;
      DateTime startTime = expectedDate.copyWith(hour: 15);
      TimeTrackModel timeTrackOpen = TimeTrackModel(
        id: 1,
        idEmployee: employeeId,
        startTime: startTime,
      );

      when(() => mockDataSource.getOpenTracking(any<int>())).thenAnswer((_) async => timeTrackOpen);
      when(
        () => mockDataSource.stopTimeTrack(
          any<TimeTrackEntity>(),
          secondTimeTrack: any<TimeTrackEntity>(named: 'secondTimeTrack'),
        ),
      ).thenAnswer((_) async => throw MockDatabaseException());

      Either<Failure, void> eitherObtained = await repository.stopTracking(1);
      expect(eitherObtained.isLeft(), true);
      eitherObtained.fold((failure) {
        expect(failure, isA<DatabaseFailure>());
      }, (value) {});
    });

    test('Throw Unexpected Exception', () async {
      int employeeId = 1;
      DateTime startTime = expectedDate.copyWith(hour: 15);
      TimeTrackModel timeTrackOpen = TimeTrackModel(
        id: 1,
        idEmployee: employeeId,
        startTime: startTime,
      );

      when(() => mockDataSource.getOpenTracking(any<int>())).thenAnswer((_) async => timeTrackOpen);
      when(
        () => mockDataSource.stopTimeTrack(
          any<TimeTrackEntity>(),
          secondTimeTrack: any<TimeTrackEntity>(named: 'secondTimeTrack'),
        ),
      ).thenAnswer((_) => throw Exception());

      Either<Failure, void> eitherObtained = await repository.stopTracking(1);
      expect(eitherObtained.isLeft(), true);
      eitherObtained.fold((failure) {
        expect(failure, isA<UnexpectedFailure>());
      }, (value) {});
    });

    test('Throw Object Not Found By Id Exception', () async {
      TimeTrackModel timeTrackWithNoId = TimeTrackModel(idEmployee: 1, startTime: expectedDate);

      when(
        () => mockDataSource.getOpenTracking(any<int>()),
      ).thenAnswer((_) async => timeTrackWithNoId);
      when(
        () => mockDataSource.stopTimeTrack(any<TimeTrackEntity>()),
      ).thenAnswer((_) => throw ObjectNotFoundByIdException(''));

      Either<Failure, void> eitherObtained = await repository.stopTracking(1);
      expect(eitherObtained.isLeft(), true);
      eitherObtained.fold((failure) {
        expect(failure, isA<NoObjectsFoundFailure>());
      }, (value) {});
    });

    test('Throw No Objects Modified Exception', () async {
      TimeTrackModel timeTrack = TimeTrackModel(id: 1, idEmployee: 1, startTime: expectedDate);

      when(() => mockDataSource.getOpenTracking(any<int>())).thenAnswer((_) async => timeTrack);
      when(
        () => mockDataSource.stopTimeTrack(any<TimeTrackEntity>()),
      ).thenAnswer((_) => throw NoObjectsModifiedException(''));

      Either<Failure, void> eitherObtained = await repository.stopTracking(1);
      expect(eitherObtained.isLeft(), true);
      eitherObtained.fold((failure) {
        expect(failure, isA<NoObjectsModifiedFailure>());
      }, (value) {});
    });
  });

  group('Insert Time Track', () {
    test('Insert Time Track', () async {
      int employeeId = 1;
      DateTime startTime = expectedDate.copyWith(hour: 15);
      TimeTrackEntity timeTrack = TimeTrackEntity(
        idEmployee: employeeId,
        startTime: startTime,
        finishTime: startTime.copyWith(hour: 20),
      );

      when(() => mockDataSource.insertTimeTrack(any<TimeTrackEntity>())).thenAnswer((_) async => 1);

      Either<Failure, int> eitherObtained = await repository.insertTimeTrack(timeTrack);
      expect(eitherObtained.isRight(), true);
      eitherObtained.fold((failure) {}, (insertedId) {
        expect(insertedId, 1);
      });
    });

    test('Throw Database Exception', () async {
      int employeeId = 1;
      DateTime startTime = expectedDate.copyWith(hour: 15);
      TimeTrackEntity timeTrack = TimeTrackEntity(
        idEmployee: employeeId,
        startTime: startTime,
        finishTime: startTime.copyWith(hour: 20),
      );

      when(
        () => mockDataSource.insertTimeTrack(any<TimeTrackEntity>()),
      ).thenAnswer((_) async => throw MockDatabaseException());

      Either<Failure, void> eitherObtained = await repository.insertTimeTrack(timeTrack);
      expect(eitherObtained.isLeft(), true);
      eitherObtained.fold((failure) {
        expect(failure, isA<DatabaseFailure>());
      }, (value) {});
    });

    test('Throw Unexpected Exception', () async {
      DateTime startTime = expectedDate.copyWith(hour: 15);
      TimeTrackEntity timeTrack = TimeTrackEntity(
        idEmployee: 1,
        startTime: startTime,
        finishTime: startTime.copyWith(hour: 20),
      );

      when(
        () => mockDataSource.insertTimeTrack(any<TimeTrackEntity>()),
      ).thenAnswer((_) => throw Exception());

      Either<Failure, void> eitherObtained = await repository.insertTimeTrack(timeTrack);
      expect(eitherObtained.isLeft(), true);
      eitherObtained.fold((failure) {
        expect(failure, isA<UnexpectedFailure>());
      }, (value) {});
    });
  });

  group('Update Time Track', () {
    test('Update Time Track', () async {
      TimeTrackEntity timeTrack = TimeTrackEntity(id: 2, idEmployee: 2, startTime: expectedDate);

      when(
        () => mockDataSource.updateTimeTrack(any<TimeTrackEntity>()),
      ).thenAnswer((_) async => timeTrack);

      Either<Failure, void> either = await repository.updateTimeTrack(timeTrack);
      expect(either.isRight(), true);
    });

    test('Throw No Objects Modified Exception', () async {
      TimeTrackEntity timeTrack = TimeTrackEntity(id: 1, idEmployee: 1, startTime: expectedDate);

      when(
        () => mockDataSource.updateTimeTrack(any<TimeTrackEntity>()),
      ).thenAnswer((_) => throw NoObjectsModifiedException(''));

      Either<Failure, void> eitherObtained = await repository.updateTimeTrack(timeTrack);
      expect(eitherObtained.isLeft(), true);
      eitherObtained.fold((failure) {
        expect(failure, isA<NoObjectsModifiedFailure>());
      }, (value) {});
    });

    test('Throw Database Exception', () async {
      int employeeId = 1;
      DateTime startTime = expectedDate.copyWith(hour: 15);
      TimeTrackEntity timeTrack = TimeTrackEntity(
        idEmployee: employeeId,
        startTime: startTime,
        finishTime: startTime.copyWith(hour: 20),
      );

      when(
        () => mockDataSource.updateTimeTrack(any<TimeTrackEntity>()),
      ).thenAnswer((_) async => throw MockDatabaseException());

      Either<Failure, void> eitherObtained = await repository.updateTimeTrack(timeTrack);
      expect(eitherObtained.isLeft(), true);
      eitherObtained.fold((failure) {
        expect(failure, isA<DatabaseFailure>());
      }, (value) {});
    });

    test('Throw Unexpected Exception', () async {
      DateTime startTime = expectedDate.copyWith(hour: 15);
      TimeTrackEntity timeTrack = TimeTrackEntity(
        idEmployee: 1,
        startTime: startTime,
        finishTime: startTime.copyWith(hour: 20),
      );

      when(
        () => mockDataSource.updateTimeTrack(any<TimeTrackEntity>()),
      ).thenAnswer((_) => throw Exception());

      Either<Failure, void> eitherObtained = await repository.updateTimeTrack(timeTrack);
      expect(eitherObtained.isLeft(), true);
      eitherObtained.fold((failure) {
        expect(failure, isA<UnexpectedFailure>());
      }, (value) {});
    });
  });

  group('Delete Time Track', () {
    test('Delete Time Track', () async {
      TimeTrackEntity timeTrack = TimeTrackEntity(id: 2, idEmployee: 2, startTime: expectedDate);

      when(
        () => mockDataSource.deleteTimeTrack(any<TimeTrackEntity>()),
      ).thenAnswer((_) async => timeTrack);

      Either<Failure, void> either = await repository.deleteTimeTrack(timeTrack);
      expect(either.isRight(), true);
    });

    test('Throw No Objects Modified Exception', () async {
      TimeTrackEntity timeTrack = TimeTrackEntity(id: 1, idEmployee: 1, startTime: expectedDate);

      when(
        () => mockDataSource.deleteTimeTrack(any<TimeTrackEntity>()),
      ).thenAnswer((_) => throw NoObjectsModifiedException(''));

      Either<Failure, void> eitherObtained = await repository.deleteTimeTrack(timeTrack);
      expect(eitherObtained.isLeft(), true);
      eitherObtained.fold((failure) {
        expect(failure, isA<NoObjectsModifiedFailure>());
      }, (value) {});
    });

    test('Throw Database Exception', () async {
      int employeeId = 1;
      DateTime startTime = expectedDate.copyWith(hour: 15);
      TimeTrackEntity timeTrack = TimeTrackEntity(
        idEmployee: employeeId,
        startTime: startTime,
        finishTime: startTime.copyWith(hour: 20),
      );

      when(
        () => mockDataSource.deleteTimeTrack(any<TimeTrackEntity>()),
      ).thenAnswer((_) async => throw MockDatabaseException());

      Either<Failure, void> eitherObtained = await repository.deleteTimeTrack(timeTrack);
      expect(eitherObtained.isLeft(), true);
      eitherObtained.fold((failure) {
        expect(failure, isA<DatabaseFailure>());
      }, (value) {});
    });

    test('Throw Unexpected Exception', () async {
      DateTime startTime = expectedDate.copyWith(hour: 15);
      TimeTrackEntity timeTrack = TimeTrackEntity(
        idEmployee: 1,
        startTime: startTime,
        finishTime: startTime.copyWith(hour: 20),
      );

      when(
        () => mockDataSource.deleteTimeTrack(any<TimeTrackEntity>()),
      ).thenAnswer((_) => throw Exception());

      Either<Failure, void> eitherObtained = await repository.deleteTimeTrack(timeTrack);
      expect(eitherObtained.isLeft(), true);
      eitherObtained.fold((failure) {
        expect(failure, isA<UnexpectedFailure>());
      }, (value) {});
    });
  });

  group('Get Time Trackings By Date Range', () {
    test('Get Time Trackings By Date Range', () async {
      List<TimeTrackModel> timeTrackings = [
        TimeTrackModel(id: 1, idEmployee: 2, startTime: expectedDate),
        TimeTrackModel(id: 2, idEmployee: 2, startTime: expectedDate),
        TimeTrackModel(id: 3, idEmployee: 3, startTime: expectedDate),
        TimeTrackModel(id: 4, idEmployee: 1, startTime: expectedDate),
      ];

      when(
        () => mockDataSource.getTimeTrackingsByDateRange(any<DateTime>(), any<DateTime>()),
      ).thenAnswer((_) async => timeTrackings);

      Either<Failure, List<TimeTrackEntity>> either = await repository.getTimeTrackingsByDateRange(
        expectedDate,
        expectedDate.copyWith(hour: 15),
      );
      expect(either.isRight(), true);
      either.fold((failure) {}, (result) {
        expect(result.length, 4);
      });
    });

    test('Throw Database Exception', () async {
      when(
        () => mockDataSource.getTimeTrackingsByDateRange(any<DateTime>(), any<DateTime>()),
      ).thenAnswer((_) async => throw MockDatabaseException());

      Either<Failure, void> eitherObtained = await repository.getTimeTrackingsByDateRange(
        expectedDate,
        expectedDate,
      );
      expect(eitherObtained.isLeft(), true);
      eitherObtained.fold((failure) {
        expect(failure, isA<DatabaseFailure>());
      }, (value) {});
    });

    test('Throw Unexpected Exception', () async {
      when(
        () => mockDataSource.getTimeTrackingsByDateRange(any<DateTime>(), any<DateTime>()),
      ).thenAnswer((_) => throw Exception());

      Either<Failure, void> eitherObtained = await repository.getTimeTrackingsByDateRange(
        expectedDate,
        expectedDate,
      );
      expect(eitherObtained.isLeft(), true);
      eitherObtained.fold((failure) {
        expect(failure, isA<UnexpectedFailure>());
      }, (value) {});
    });
  });

  group('Get Open Time Trackings', () {
    test('Get Time Trackings By Date Range', () async {
      List<TimeTrackModel> timeTrackings = [
        TimeTrackModel(id: 1, idEmployee: 2, startTime: expectedDate),
        TimeTrackModel(id: 2, idEmployee: 2, startTime: expectedDate),
        TimeTrackModel(id: 3, idEmployee: 3, startTime: expectedDate),
        TimeTrackModel(id: 4, idEmployee: 1, startTime: expectedDate),
      ];

      when(() => mockDataSource.getOpenTrackings()).thenAnswer((_) async => timeTrackings);

      Either<Failure, List<TimeTrackEntity>> either = await repository.getOpenTrackings();
      expect(either.isRight(), true);
      either.fold((failure) {}, (result) {
        expect(result.length, 4);
      });
    });

    test('Throw Database Exception', () async {
      when(
        () => mockDataSource.getOpenTrackings(),
      ).thenAnswer((_) async => throw MockDatabaseException());

      Either<Failure, void> eitherObtained = await repository.getOpenTrackings();
      expect(eitherObtained.isLeft(), true);
      eitherObtained.fold((failure) {
        expect(failure, isA<DatabaseFailure>());
      }, (value) {});
    });

    test('Throw Unexpected Exception', () async {
      when(() => mockDataSource.getOpenTrackings()).thenAnswer((_) => throw Exception());

      Either<Failure, void> eitherObtained = await repository.getOpenTrackings();
      expect(eitherObtained.isLeft(), true);
      eitherObtained.fold((failure) {
        expect(failure, isA<UnexpectedFailure>());
      }, (value) {});
    });
  });

  group('Get Open Time Tracking', () {
    test('Get Time Tracking By Id', () async {
      int employeeId = 1;
      TimeTrackModel timeTrack = TimeTrackModel(
        id: 1,
        idEmployee: employeeId,
        startTime: expectedDate,
      );

      when(() => mockDataSource.getOpenTracking(any<int>())).thenAnswer((_) async => timeTrack);

      Either<Failure, TimeTrackEntity> either = await repository.getOpenTracking(employeeId);
      expect(either.isRight(), true);
      either.fold((failure) {}, (result) {
        expect(result.idEmployee, employeeId);
      });
    });

    test('Throw Unexpected Open Time Track Value Exception', () async {
      when(
        () => mockDataSource.getOpenTracking(any<int>()),
      ).thenAnswer((_) => throw UnexpectedOpenTimeTrackValueException(''));

      Either<Failure, void> eitherObtained = await repository.getOpenTracking(1);
      expect(eitherObtained.isLeft(), true);
      eitherObtained.fold((failure) {
        expect(failure, isA<UnexpectedOpenTimeTrackValueFailure>());
      }, (value) {});
    });

    test('Throw Object Not Found By Id Exception', () async {
      when(
        () => mockDataSource.getOpenTracking(any<int>()),
      ).thenAnswer((_) => throw ObjectNotFoundByIdException(''));

      Either<Failure, void> eitherObtained = await repository.getOpenTracking(1);
      expect(eitherObtained.isLeft(), true);
      eitherObtained.fold((failure) {
        expect(failure, isA<NoObjectsFoundFailure>());
      }, (value) {});
    });

    test('Throw Database Exception', () async {
      when(
        () => mockDataSource.getOpenTracking(any<int>()),
      ).thenAnswer((_) async => throw MockDatabaseException());

      Either<Failure, void> eitherObtained = await repository.getOpenTracking(1);
      expect(eitherObtained.isLeft(), true);
      eitherObtained.fold((failure) {
        expect(failure, isA<DatabaseFailure>());
      }, (value) {});
    });

    test('Throw Unexpected Exception', () async {
      when(() => mockDataSource.getOpenTracking(any<int>())).thenAnswer((_) => throw Exception());

      Either<Failure, void> eitherObtained = await repository.getOpenTracking(1);
      expect(eitherObtained.isLeft(), true);
      eitherObtained.fold((failure) {
        expect(failure, isA<UnexpectedFailure>());
      }, (value) {});
    });
  });
}
