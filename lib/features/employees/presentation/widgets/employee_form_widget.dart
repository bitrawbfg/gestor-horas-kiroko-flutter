import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:gestor_horas/features/employees/domain/entities/employee_entity.dart';
import 'package:gestor_horas/features/employees/presentation/viewmodels/employee_viewmodel.dart';

class EmployeeFormWidget extends StatefulWidget {
  final EmployeeEntity? employee;
  final EmployeeViewModel viewModel;

  const EmployeeFormWidget({super.key, this.employee, required this.viewModel});

  @override
  State<EmployeeFormWidget> createState() => _EmployeeFormWidgetState();
}

class _EmployeeFormWidgetState extends State<EmployeeFormWidget> {
  late final TextEditingController _nameController;
  late final TextEditingController _hoursInContractController;
  late final GlobalKey<FormState> _formKey;
  late final String descriptionActionForEmployee;

  @override
  void initState() {
    _nameController = TextEditingController(text: widget.employee?.name ?? '');
    _hoursInContractController = TextEditingController(
      text:
          (widget.employee?.hoursInContract == null ||
              widget.employee?.hoursInContract == 0)
          ? ''
          : '${widget.employee?.hoursInContract}',
    );
    _formKey = GlobalKey<FormState>();

    descriptionActionForEmployee = widget.employee == null
        ? 'Añadir nuevo empleado'
        : 'Editar empleado';

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(descriptionActionForEmployee),
      content: SizedBox(
        width: 600,
        height: 100,
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Expanded(
                    child: TextFormField(
                      autofocus: true,
                      controller: _nameController,
                      decoration: InputDecoration(labelText: 'Nombre'),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Inserta un nombre por favor';
                        }
                        return null;
                      },
                    ),
                  ),
                  SizedBox(width: 50),
                  Expanded(
                    child: TextFormField(
                      controller: _hoursInContractController,
                      decoration: InputDecoration(
                        labelText: 'Horas por contrato',
                      ),
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return null;
                        }

                        int hours = int.parse(value);

                        if (hours < 0 || hours > 40) {
                          return 'Debe estar entre 1 y 40 horas semanales';
                        }

                        return null;
                      },
                      inputFormatters: <TextInputFormatter>[
                        FilteringTextInputFormatter.digitsOnly,
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      actions: [
        ElevatedButton(
          onPressed: () => realizeAction(),
          style: ElevatedButton.styleFrom(foregroundColor: Colors.green),
          child: Text(descriptionActionForEmployee),
        ),

        // Cancel Button
        ElevatedButton(
          onPressed: () => Navigator.pop(context),
          style: ElevatedButton.styleFrom(
            foregroundColor: Colors.redAccent,
            backgroundColor: Colors.redAccent[50],
          ),
          child: Text('Cancelar'),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _hoursInContractController.dispose();

    super.dispose();
  }

  void realizeAction() async {
    EmployeeEntity? employee = widget.employee;
    EmployeeViewModel viewModel = widget.viewModel;

    if (_formKey.currentState!.validate()) {
      String name = _nameController.text;
      String hours = _hoursInContractController.text;
      int hoursInContract = hours.isEmpty ? 0 : int.parse(hours);

      EmployeeEntity currentEmployee =
          employee?.copyWith(name: name, hoursInContract: hoursInContract) ??
          EmployeeEntity(name: name, hoursInContract: hoursInContract);

      employee == null
          ? await viewModel.addEmployee(currentEmployee)
          : await viewModel.updateEmployee(currentEmployee);

      // Wait for the response of the action
      if (!mounted) return;

      if (!viewModel.hasError) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              employee == null ? 'Empleado añadido' : 'Empleado actualizado',
            ),
          ),
        );

        Navigator.pop(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Ha ocurrido un error.\n${viewModel.error!}')),
        );

        viewModel.clearError();
      }
    }
  }
}
