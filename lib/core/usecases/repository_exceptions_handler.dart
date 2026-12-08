import 'package:dartz/dartz.dart';
import 'package:logger/logger.dart';
import 'package:sqflite/sqflite.dart';

import '../error/exceptions.dart';
import '../error/failure.dart';

class RepositoryExceptionsHandler {
  static Future<Either<Failure, T>> execute<T>(Future<T> Function() operation) async {
    final logger = Logger();

    try {
      final result = await operation();

      return Right(result);
    } on DatabaseException catch (exception, stackTrace) {
      return _handleDatabaseException(exception, stackTrace, logger);
    } on NoObjectsModifiedException catch (exception, stackTrace) {
      return _handleExceptionWithMessage(
        exception.message,
        exception,
        stackTrace,
        failure: (message) => NoObjectsModifiedFailure(message),
        logger: logger,
      );
    } on UnexpectedOpenTimeTrackValueException catch (exception, stackTrace) {
      return _handleExceptionWithMessage(
        exception.message,
        exception,
        stackTrace,
        failure: (message) => UnexpectedOpenTimeTrackValueFailure(message),
        logger: logger,
      );
    } on ObjectNotFoundByIdException catch (exception, stackTrace) {
      return _handleExceptionWithMessage(
        exception.message,
        exception,
        stackTrace,
        failure: (message) => NoObjectsFoundFailure(message),
        logger: logger,
      );
    } catch (exception, stackTrace) {
      return _handleExceptionWithMessage(
        'Ha ocurrido un error inesperado',
        exception,
        stackTrace,
        failure: (message) => UnexpectedFailure(message),
        logger: logger,
      );
    }
  }

  static Left<Failure, T> _handleExceptionWithMessage<T>(
    String message,
    Object exception,
    StackTrace stackTrace, {
    required Failure Function(String message) failure,
    required Logger logger,
  }) {
    logger.e(message, error: exception, stackTrace: stackTrace);

    return Left<Failure, T>(failure(message));
  }

  static Left<Failure, T> _handleDatabaseException<T>(
    DatabaseException exception,
    StackTrace stackTrace,
    Logger logger,
  ) {
    logger.e(exception.toString(), error: exception, stackTrace: stackTrace);

    return Left<Failure, T>(DatabaseFailure(exception.toString()));
  }
}
