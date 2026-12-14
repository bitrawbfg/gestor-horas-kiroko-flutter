import 'package:flutter/material.dart';
import 'package:gestor_horas/features/employees/domain/entities/employee_entity.dart';
import 'package:gestor_horas/features/employees/presentation/viewmodels/employee_viewmodel.dart';
import 'package:gestor_horas/features/time-trackings/presentation/viewmodels/time_track_viewmodel.dart';
import 'package:provider/provider.dart';

class StartStopEmployeeShift extends StatelessWidget {
  const StartStopEmployeeShift({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer2<EmployeeViewModel, TimeTrackViewModel>(
      builder:
          (
            BuildContext context,
            EmployeeViewModel employeeViewModel,
            TimeTrackViewModel timeTrackViewModel,
            Widget? child,
          ) {
            return SingleChildScrollView(
              child: MenuAnchor(
                crossAxisUnconstrained: true,
                menuChildren: employeeViewModel.employees.map((
                  EmployeeEntity employee,
                ) {
                  timeTrackViewModel.checkIfEmployeeHasOpenTimeTrack(
                    employee.id!,
                  );

                  return SizedBox(
                    width: 220,
                    child: ListTile(
                      contentPadding: EdgeInsets.fromLTRB(20, 5, 0, 5),
                      title: Text(
                        employee.name,
                        overflow: TextOverflow.ellipsis,
                      ),
                      trailing: timeTrackViewModel.hasEmployeeOpenTimeTrack
                          ? ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                shape: CircleBorder(),
                                fixedSize: const Size(40, 40),
                                foregroundColor: Colors.blue,
                              ),
                              onPressed: () async {
                                await timeTrackViewModel
                                    .startTrackingForEmployee(employee);
                              },
                              child: Transform.translate(
                                offset: const Offset(-6, 0),
                                child: const Icon(Icons.play_arrow, size: 22),
                              ),
                            )
                          : ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                shape: CircleBorder(),
                                fixedSize: const Size(40, 40),
                                foregroundColor: Colors.red,
                              ),
                              onPressed: () async {
                                await timeTrackViewModel
                                    .stopTrackingForEmployee(employee);
                              },
                              child: Transform.translate(
                                offset: const Offset(-6, 0),
                                child: const Icon(Icons.stop_circle, size: 22),
                              ),
                            ),
                    ),
                  );
                }).toList(),
                builder:
                    (
                      BuildContext context,
                      MenuController controller,
                      Widget? child,
                    ) {
                      return ElevatedButton(
                        onPressed: () {
                          if (controller.isOpen) {
                            controller.close();
                          } else {
                            controller.open();
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          shape: CircleBorder(),
                          minimumSize: const Size(50, 50),
                        ),
                        child: const Icon(Icons.person),
                      );
                    },
              ),
            );
          },
    );
  }
}
