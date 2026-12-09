import 'package:gestor_horas/core/database/database_provider.dart';
import 'package:gestor_horas/core/error/exceptions.dart';
import 'package:gestor_horas/data/models/employee_selection_data.dart';
import 'package:gestor_horas/data/models/weekdays_enum.dart';
import 'package:gestor_horas/features/employees/data/models/employee_model.dart';
import 'package:gestor_horas/features/schedules/data/models/schedule_model.dart';
import 'package:gestor_horas/features/schedules/domain/entities/schedule_entity.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class ScheduleLocalDataSource {
  static const String scheduleTableName = 'schedules';
  static const String scheduleEmployeeTableName = 'employee_schedules';
  final DatabaseProvider _databaseProvider;
  final _getEmployeesQuery = '''
    SELECT 
      E.id AS id_employee,
      E.name,
      E.hours_in_contract,
      S.id AS id_schedule,
      S.start_time,
      S.finish_time,
      S.start_second_time,
      S.finish_second_time,
      S.weekdays,
      S.color,
      ES.assigned_week
    FROM schedules AS S
    RIGHT JOIN employee_schedules AS ES ON ES.id_schedule = S.id
    RIGHT JOIN employees AS E ON ES.id_employee = E.id
    ''';

  ScheduleLocalDataSource({required this._databaseProvider});

  Future<List<ScheduleModel>> getSchedules() async {
    final database = await _databaseProvider.database;

    final queryResults = await database.rawQuery(_getEmployeesQuery);

    Map<String, ScheduleModel> schedules = _convertQueryResultIntoScheduleWithAssignments(
      queryResults,
    );

    return schedules.values.toList();
  }

  Future<List<ScheduleModel>> getAllSchedulesByEmployee(int employeeId) async {
    final database = await _databaseProvider.database;
    final queryResults = await database.rawQuery('$_getEmployeesQuery WHERE id_employee = ?', [
      employeeId,
    ]);

    if (queryResults.isEmpty) {
      throw ObjectNotFoundByIdException(
        'No se ha encontrado un horario asignado al empleado con id $employeeId',
      );
    }

    Map<String, ScheduleModel> schedules = _convertQueryResultIntoScheduleWithAssignments(
      queryResults,
    );

    return schedules.values.toList();
  }

  Future<ScheduleModel> getScheduleById(int id) async {
    final database = await _databaseProvider.database;
    final queryResults = await database.rawQuery('$_getEmployeesQuery WHERE id_schedule = ?', [id]);

    Map<String, ScheduleModel> schedules = _convertQueryResultIntoScheduleWithAssignments(
      queryResults,
    );

    if (queryResults.isEmpty) {
      throw ObjectNotFoundByIdException('No se ha encontrado un horario con id $id');
    }

    return schedules.values.first;
  }

  Future<int> insertSchedule(ScheduleEntity schedule) async {
    final database = await _databaseProvider.database;

    return await database.transaction((transaction) async {
      int insertedId = await transaction.insert(
        scheduleTableName,
        ScheduleModel.fromEntity(schedule).toJson(),
      );

      await _insertEmployeeWeekAssignments(ScheduleModel.fromEntity(schedule), transaction);

      return insertedId;
    });
  }

  Future<void> updateSchedule(ScheduleEntity schedule) async {
    final database = await _databaseProvider.database;

    int changesMade = await database.transaction((transaction) async {
      int changes = await transaction.update(
        scheduleTableName,
        ScheduleModel.fromEntity(schedule).toJson(),
        where: 'id = ?',
        whereArgs: [schedule.id],
      );

      await _deleteEmployeeWeekAssignments(transaction, ScheduleModel.fromEntity(schedule));
      await _insertEmployeeWeekAssignments(ScheduleModel.fromEntity(schedule), transaction);

      return changes;
    });

    if (changesMade != 1) {
      throw NoObjectsModifiedException('El horario no se ha podido modificar.');
    }
  }

  Future<void> deleteSchedule(ScheduleEntity schedule) async {
    final database = await _databaseProvider.database;

    int changesMade = await database.transaction((transaction) async {
      await _deleteEmployeeWeekAssignments(transaction, ScheduleModel.fromEntity(schedule));

      return transaction.delete(scheduleTableName, where: 'id = ?', whereArgs: [schedule.id]);
    });

    if (changesMade != 1) {
      throw NoObjectsModifiedException('El horario no se ha podido eliminar.');
    }
  }

  Future<void> _insertEmployeeWeekAssignments(
    ScheduleModel schedule,
    Transaction transaction,
  ) async {
    if (schedule.employeeWeekAssignments.isNotEmpty) {
      var batch = transaction.batch();

      for (var assignment in schedule.employeeWeekAssignments) {
        Map<String, Object?> json = {
          'id_employee': assignment.selectedEmployee!.id,
          'id_schedule': schedule.id,
          'assigned_week': assignment.weekdayEnum,
        };

        batch.insert('table', json);
      }

      await batch.commit();
    }
  }

  Future<void> _deleteEmployeeWeekAssignments(
    Transaction transaction,
    ScheduleModel schedule,
  ) async {
    await transaction.delete(
      scheduleEmployeeTableName,
      where: 'id_schedule = ?',
      whereArgs: [schedule.id],
    );
  }

  Map<String, ScheduleModel> _convertQueryResultIntoScheduleWithAssignments(
    List<Map<String, Object?>> queryResults,
  ) {
    Map<String, ScheduleModel> schedules = {};

    for (var row in queryResults) {
      String scheduleId = row['id_schedule'].toString();
      EmployeeModel? employee = row['id_employee'] != null ? EmployeeModel.fromJson(row) : null;
      String weekAssigned = row['assigned_week'] != null ? row['assigned_week'].toString() : '';

      if (!schedules.containsKey(scheduleId)) {
        schedules[scheduleId] = ScheduleModel.fromJson(row);
      }

      if (employee != null) {
        ScheduleModel currentSchedules = schedules[scheduleId]!;

        schedules[scheduleId] = currentSchedules.copyWith(
          employeeWeekAssignments: [
            ...currentSchedules.employeeWeekAssignments,
            EmployeeSelectionData(
              selectedEmployee: employee.toEntity(),
              weekdayEnum: WeekdaysEnumExtension.fromValue(weekAssigned),
            ),
          ],
        );
      }
    }

    return schedules;
  }
}
