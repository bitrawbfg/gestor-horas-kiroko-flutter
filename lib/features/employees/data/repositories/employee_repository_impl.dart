import 'package:dartz/dartz.dart';
import 'package:gestor_horas/core/error/failure.dart';
import 'package:gestor_horas/core/usecases/repository_exceptions_handler.dart';
import 'package:gestor_horas/features/employees/data/datasources/employee_local_data_source.dart';
import 'package:gestor_horas/features/employees/data/models/employee_model.dart';
import 'package:gestor_horas/features/employees/domain/entities/employee_entity.dart';
import 'package:gestor_horas/features/employees/domain/repositories/employee_repository.dart';

class EmployeeRepositoryImpl implements EmployeeRepository {
  final EmployeeLocalDataSource dataSource;

  EmployeeRepositoryImpl({required this.dataSource});

  @override
  Future<Either<Failure, int>> insertEmployee(EmployeeEntity employee) async {
    return await RepositoryExceptionsHandler.execute(() => dataSource.insertEmployee(employee));
  }

  @override
  Future<Either<Failure, void>> updateEmployee(EmployeeEntity employee) async {
    return await RepositoryExceptionsHandler.execute(() => dataSource.updateEmployee(employee));
  }

  @override
  Future<Either<Failure, void>> deleteEmployee(EmployeeEntity employee) async {
    return await RepositoryExceptionsHandler.execute(() => dataSource.deleteEmployee(employee));
  }

  @override
  Future<Either<Failure, List<EmployeeEntity>>> getEmployees() async {
    Either<Failure, List<EmployeeModel>> either = await RepositoryExceptionsHandler.execute(
      () => dataSource.getEmployees(),
    );

    return either.map(
      (employeesList) => employeesList.map((employee) => employee.toEntity()).toList(),
    );
  }

  @override
  Future<Either<Failure, EmployeeEntity>> getEmployeeById(int id) async {
    Either<Failure, EmployeeModel> either = await RepositoryExceptionsHandler.execute(
      () => dataSource.getEmployeeById(id),
    );

    return either.map((employee) => employee.toEntity());
  }

  @override
  Future<Either<Failure, List<EmployeeEntity>>> getEmployeesByName(String name) async {
    Either<Failure, List<EmployeeModel>> either = await RepositoryExceptionsHandler.execute(
      () => dataSource.getEmployeesByName(name),
    );

    return either.map(
      (employeesList) => employeesList.map((employee) => employee.toEntity()).toList(),
    );
  }
}
