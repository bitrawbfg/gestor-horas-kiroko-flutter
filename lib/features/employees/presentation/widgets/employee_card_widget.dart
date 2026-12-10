import 'package:flutter/material.dart';
import 'package:gestor_horas/features/employees/domain/entities/employee_entity.dart';

class EmployeeCardWidget extends StatelessWidget {
  final EmployeeEntity employee;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const EmployeeCardWidget({
    super.key,
    required this.employee,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: CircleAvatar(child: Text(employee.name.substring(0, 1).toUpperCase())),
        title: Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            Expanded(flex: 1, child: Text(employee.name, overflow: TextOverflow.ellipsis)),
            Expanded(
              flex: 2,
              child: Text(
                employee.hoursInContract == 0 ? '' : '${employee.hoursInContract} horas/semana',
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              onPressed: () {
                onEdit();
              },
              icon: Icon(Icons.edit),
            ),
            IconButton(
              onPressed: () {
                onDelete();
              },
              icon: Icon(Icons.delete),
            ),
          ],
        ),
      ),
    );
  }
}
