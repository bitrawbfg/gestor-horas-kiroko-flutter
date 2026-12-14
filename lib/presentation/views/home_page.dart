import 'package:flutter/material.dart';
import 'package:flutter_side_menu/flutter_side_menu.dart';
import 'package:gestor_horas/features/schedules/presentation/pages/schedules_page.dart';
import 'package:gestor_horas/features/time-trackings/presentation/pages/time_track_page.dart';
import 'package:gestor_horas/presentation/widgets/start_stop_employee_shift_widget.dart';
import 'package:gestor_horas/features/employees/presentation/pages/employees_page.dart';

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  int _selectedIndex = 0;

  static final List<Widget> _widgetOptions = <Widget>[
    const TimeTrackPage(),
    const EmployeesPage(),
    const SchedulesPage(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.orangeAccent[100],
        title: const Text('Kiroko'),
        leading: const Icon(Icons.house_rounded, size: 40),
        actions: [StartStopEmployeeShift()],
        automaticallyImplyActions: false,
      ),
      body: Row(
        children: [
          SideMenu(
            builder: (data) => SideMenuData(
              items: [
                SideMenuItemDataTile(
                  isSelected: false,
                  onTap: () {
                    _onItemTapped(0);
                  },
                  title: 'Hoja de Horas',
                  icon: const Icon(Icons.hourglass_bottom),
                ),
                SideMenuItemDataTile(
                  isSelected: false,
                  onTap: () {
                    _onItemTapped(1);
                  },
                  title: 'Empleados',
                  icon: const Icon(Icons.people),
                ),
                SideMenuItemDataTile(
                  isSelected: false,
                  onTap: () {
                    _onItemTapped(2);
                  },
                  title: 'Horarios',
                  icon: const Icon(Icons.schedule),
                ),
              ],
            ),
          ),
          Expanded(child: _widgetOptions[_selectedIndex]),
        ],
      ),
    );
  }
}
