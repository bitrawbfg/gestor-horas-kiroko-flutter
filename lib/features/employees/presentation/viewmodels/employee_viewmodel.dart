import 'package:dartz/dartz.dart';
import 'package:gestor_horas/core/error/failure.dart';
import 'package:gestor_horas/features/employees/domain/entities/employee_entity.dart';
import 'package:gestor_horas/features/employees/domain/repositories/employee_repository.dart';
import 'package:gestor_horas/presentation/view_models/base_viewmodel.dart';

class EmployeeViewModel extends BaseViewModel {
  final EmployeeRepository _employeesRepository;

  EmployeeViewModel({required this._employeesRepository});

  List<EmployeeEntity> _employees = [];

  List<EmployeeEntity> get employees => _employees;

  EmployeeEntity? _selectedEmployee;

  EmployeeEntity? get selectedEmployee => _selectedEmployee;

  set setSelectedEmployee(EmployeeEntity value) {
    _selectedEmployee = value;

    notifyListeners();
  }

  Future<void> getEmployees({List<EmployeeEntity>? employees}) async {
    super.setLoading(true);

    if (employees == null) {
      Either<Failure, List<EmployeeEntity>> employees =
          await _employeesRepository.getEmployees();

      employees.fold((failure) => setError(failure.message), (employees) {
        _employees = employees;
      });
    } else {
      _employees = employees;
    }

    super.setLoading(false);
    notifyListeners();
  }

  Future<void> getEmployeesById(int id) async {
    Either<Failure, EmployeeEntity> either = await _employeesRepository
        .getEmployeeById(id);

    either.fold(
      (failure) => super.setError(failure.message),
      (employee) => _selectedEmployee = employee,
    );
  }

  Future<void> getEmployeesByName(String name) async {
    Either<Failure, List<EmployeeEntity>> either = await _employeesRepository
        .getEmployeesByName(name);

    either.fold(
      (failure) => super.setError(failure.message),
      (employees) => getEmployees(employees: employees),
    );
  }

  Future<void> addEmployee(EmployeeEntity employee) async {
    Either<Failure, int> either = await _employeesRepository.insertEmployee(
      employee,
    );

    either.fold(
      (failure) => setError(failure.message),
      (employeeId) => getEmployees(),
    );
  }

  Future<void> updateEmployee(EmployeeEntity employee) async {
    Either<Failure, void> either = await _employeesRepository.updateEmployee(
      employee,
    );

    either.fold((failure) => setError(failure.message), (_) => getEmployees());
  }

  Future<void> deleteEmployee(EmployeeEntity employee) async {
    Either<Failure, void> either = await _employeesRepository.deleteEmployee(
      employee,
    );

    either.fold((failure) => setError(failure.message), (_) => getEmployees());
  }
}
