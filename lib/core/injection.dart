import 'package:gestor_horas/core/database/database_helper.dart';
import 'package:gestor_horas/core/database/database_provider.dart';
import 'package:gestor_horas/features/employees/data/datasources/employee_local_data_source.dart';
import 'package:gestor_horas/features/employees/data/repositories/employee_repository_impl.dart';
import 'package:gestor_horas/features/schedules/data/datasources/schedule_local_data_source.dart';
import 'package:gestor_horas/features/schedules/data/repositories/schedule_repository_impl.dart';
import 'package:gestor_horas/features/schedules/domain/repositories/schedule_repository.dart';
import 'package:gestor_horas/features/time-trackings/data/datasources/time_track_local_data_source.dart';
import 'package:gestor_horas/features/time-trackings/data/repositories/time_track_repository_impl.dart';
import 'package:gestor_horas/features/employees/domain/repositories/employee_repository.dart';
import 'package:gestor_horas/features/time-trackings/domain/repositories/time_track_repository.dart';
import 'package:gestor_horas/features/schedules/presentation/viewmodels/schedule_view_model.dart';
import 'package:gestor_horas/features/time-trackings/presentation/viewmodels/time_track_viewmodel.dart';
import 'package:gestor_horas/features/employees/presentation/viewmodels/employee_viewmodel.dart';
import 'package:get_it/get_it.dart';
import 'package:gestor_horas/presentation/view_models/date_view_model.dart';
import 'package:side_panel/side_panel.dart';

final locator = GetIt.instance;

Future<void> setupLocator() async {
  DatabaseProvider databaseProvider = DatabaseHelper();

  TimeTrackLocalDataSource timeTrackDataSource = TimeTrackLocalDataSource(
    databaseProvider: databaseProvider,
  );
  EmployeeLocalDataSource employeeDataSource = EmployeeLocalDataSource(
    databaseProvider: databaseProvider,
  );
  ScheduleLocalDataSource scheduleDataSource = ScheduleLocalDataSource(
    databaseProvider: databaseProvider,
  );

  TimeTrackRepository timeTrackRepository = TimeTrackRepositoryImpl(
    dataSource: timeTrackDataSource,
  );
  EmployeeRepository employeeRepository = EmployeeRepositoryImpl(dataSource: employeeDataSource);
  ScheduleRepository scheduleRepository = ScheduleRepositoryImpl(dataSource: scheduleDataSource);

  DateViewModel dateViewModel = DateViewModel();
  EmployeeViewModel employeeViewModel = EmployeeViewModel(
    employeesRepository: employeeRepository,
    timeTrackRepository: timeTrackRepository,
  );
  SidePanelController sidePanelController = SidePanelController();
  ScheduleViewModel scheduleViewModel = ScheduleViewModel(scheduleRepository: scheduleRepository);
  TimeTrackViewModel timeTrackViewModel = TimeTrackViewModel(
    timeTrackRepository: timeTrackRepository,
    dateViewModel: dateViewModel,
  );

  locator.registerLazySingleton<DateViewModel>(() => dateViewModel);
  locator.registerLazySingleton<EmployeeViewModel>(() => employeeViewModel);
  locator.registerLazySingleton<SidePanelController>(() => sidePanelController);
  locator.registerLazySingleton<ScheduleViewModel>(() => scheduleViewModel);
  locator.registerLazySingleton<TimeTrackViewModel>(() => timeTrackViewModel);
}
