import 'package:flutter_test/flutter_test.dart';
import 'package:gestor_horas/core/database/database_memory.dart';
import 'package:gestor_horas/features/schedules/data/datasources/schedule_local_data_source.dart';
import 'package:gestor_horas/features/schedules/data/models/schedule_model.dart';

void main() {
  late DatabaseMemory databaseMemory;
  late ScheduleLocalDataSource dataSource;

  setUp(() async {
    databaseMemory = DatabaseMemory();
    await databaseMemory.database;
    dataSource = ScheduleLocalDataSource(databaseHelper: databaseMemory);
  });

  group('Get Schedules', () {
    test('Get All Schedules', () async {
      List<ScheduleModel> schedules = await dataSource.getSchedules();

      final schedule1 = schedules.firstWhere((test) => test.id == 1);
      final schedule2 = schedules.firstWhere((test) => test.id == 2);
      final schedule3 = schedules.firstWhere((test) => test.id == 3);
      final schedule4 = schedules.firstWhere((test) => test.id == 4);

      expect(schedules.length, 4);
      expect(schedule1.employeeWeekAssignments.length, 3);
      expect(schedule2.employeeWeekAssignments.length, 3);
      expect(schedule3.employeeWeekAssignments.length, 3);
      expect(schedule4.employeeWeekAssignments.length, 1);
    });

    test('Get Schedules By Employee', () async {
      List<ScheduleModel> schedules = await dataSource.getAllSchedulesByEmployee(4);

      final schedule1 = schedules.firstWhere((test) => test.id == 1);
      final schedule3 = schedules.firstWhere((test) => test.id == 3);

      expect(schedules.length, 2);
      expect(schedule1.employeeWeekAssignments.length, 1);
      expect(schedule3.employeeWeekAssignments.length, 1);
    });

    test('Get Schedules By Id', () async {
      ScheduleModel schedule = await dataSource.getScheduleById(7);

      expect(schedule.id, 1);
      expect(schedule.employeeWeekAssignments.length, 3);
    });
  });
}
