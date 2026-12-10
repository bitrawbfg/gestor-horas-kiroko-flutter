import 'package:flutter/material.dart';
import 'package:gestor_horas/features/employees/domain/entities/employee_entity.dart';
import 'package:gestor_horas/features/employees/presentation/viewmodels/employee_viewmodel.dart';
import 'package:gestor_horas/features/employees/presentation/widgets/employee_card_widget.dart';
import 'package:gestor_horas/features/employees/presentation/widgets/employee_form_widget.dart';
import 'package:provider/provider.dart';

class EmployeesPage extends StatefulWidget {
  const EmployeesPage({super.key});

  @override
  State<EmployeesPage> createState() => _EmployeesPageState();
}

class _EmployeesPageState extends State<EmployeesPage> {
  final TextEditingController _searchBarController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Consumer<EmployeeViewModel>(
      builder: (context, viewModel, child) {
        return Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            children: [
              // Top search bar
              Row(
                spacing: 20,
                children: [
                  Expanded(
                    child: SearchBar(
                      leading: Icon(Icons.search),
                      hintText: 'Buscar empleados...',
                      controller: _searchBarController,
                      onChanged: (search) async {
                        await viewModel.getEmployeesByName(search);
                      },
                    ),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      _showEmployeeForm(viewModel: viewModel);
                    },
                    style: ButtonStyle(
                      fixedSize: WidgetStateProperty.all<Size>(Size(200, 60)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [Icon(Icons.add), Text('Añadir empleado')],
                    ),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: SizedBox(height: 10, child: Divider()),
              ),
              // Employees List
              _employeeListManagerWidget(viewModel),
            ],
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    _searchBarController.dispose();
    super.dispose();
  }

  void _showEmployeeForm({EmployeeEntity? employee, required EmployeeViewModel viewModel}) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return EmployeeFormWidget(employee: employee, viewModel: viewModel,);
      },
    );
  }

  Widget _employeeListManagerWidget(EmployeeViewModel viewModel) {
    if (viewModel.isLoading) {
      return Expanded(child: Center(child: CircularProgressIndicator()));
    }

    if (viewModel.hasError) {
      return Expanded(child: Center(child: Placeholder()));
    }

    bool isEmployeesListEmpty = viewModel.employees.isEmpty;

    if (isEmployeesListEmpty) {
      if (_searchBarController.text.isEmpty) {
        return Expanded(
          child: Column(
            spacing: 20,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('Añade un nuevo empleado'),
              ElevatedButton(
                onPressed: () {
                  _showEmployeeForm(viewModel: viewModel);
                },
                style: ButtonStyle(
                  fixedSize: WidgetStateProperty.all<Size>(Size(200, 60)),
                ),
                child: Text('Añadir'),
              ),
            ],
          ),
        );
      }

      return Expanded(
        child: Column(
          spacing: 20,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'No se han encontrado empleados con el nombre "${_searchBarController.text}"',
            ),
          ],
        ),
      );
    } else {
      return Expanded(
        child: ListView.builder(
          itemCount: viewModel.employees.length,
          shrinkWrap: true,
          itemBuilder: (BuildContext context, int index) {
            EmployeeEntity employee = viewModel.employees[index];

            return EmployeeCardWidget(
              employee: employee,
              onEdit: () => _showEmployeeForm(viewModel: viewModel, employee: employee),
              onDelete: () => viewModel.deleteEmployee(employee),
            );
          },
        ),
      );
    }
  }
}
