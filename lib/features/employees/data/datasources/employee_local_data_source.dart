import 'package:gestor_horas/core/database/database_provider.dart';
import 'package:gestor_horas/core/error/exceptions.dart';
import 'package:gestor_horas/features/employees/data/models/employee_model.dart';
import 'package:gestor_horas/features/employees/domain/entities/employee_entity.dart';

class EmployeeLocalDataSource {
  static const String employeeTableName = 'employees';
  final DatabaseProvider _databaseProvider;

  EmployeeLocalDataSource({required this._databaseProvider});

  Future<List<EmployeeModel>> getEmployees() async {
    final database = await _databaseProvider.database;

    final List<Map<String, dynamic>> employeeQueryResults = await database.rawQuery(
      '''SELECT *, E.id AS id_employee FROM employees as E 
          LEFT JOIN employee_schedules AS ES ON E.id = ES.id_employee 
          LEFT JOIN schedules AS S ON S.id = ES.id_schedule''',
    );

    return employeeQueryResults.map((employee) => EmployeeModel.fromJson(employee)).toList();
  }

  Future<EmployeeModel> getEmployeeById(int id) async {
    final database = await _databaseProvider.database;

    final List<Map<String, dynamic>> employeeQueryResults = await database.query(
      employeeTableName,
      where: 'id = ?',
      whereArgs: [id],
    );

    if (employeeQueryResults.isEmpty) {
      throw ObjectNotFoundByIdException('El empleado con id $id no existe');
    }

    return EmployeeModel.fromJson(employeeQueryResults.first);
  }

  Future<List<EmployeeModel>> getEmployeesByName(String name) async {
    final database = await _databaseProvider.database;

    final List<Map<String, dynamic>> employeeQueryResults = await database.query(
      employeeTableName,
      where: 'name LIKE ?',
      whereArgs: ['%$name%'],
    );

    return employeeQueryResults.map((employee) => EmployeeModel.fromJson(employee)).toList();
  }

  Future<int> insertEmployee(EmployeeEntity employee) async {
    final database = await _databaseProvider.database;

    return await database.transaction(
      (transaction) => transaction.insert(employeeTableName, EmployeeModel.fromEntity(employee).toJson()),
    );
  }

  Future<int> updateEmployee(EmployeeEntity employee) async {
    final database = await _databaseProvider.database;

    return await database.transaction(
      (transaction) => transaction.update(
        employeeTableName,
        EmployeeModel.fromEntity(employee).toJson(),
        where: 'id = ?',
        whereArgs: [employee.id],
      ),
    );
  }

  Future<int> deleteEmployee(EmployeeEntity employee) async {
    final database = await _databaseProvider.database;

    return await database.transaction(
      (transaction) =>
          transaction.delete(employeeTableName, where: 'id = ?', whereArgs: [employee.id]),
    );
  }
}
