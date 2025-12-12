import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/date_symbol_data_local.dart';

// Core
import 'core/theme/app_theme.dart';

// Data Layer
import 'data/datasources/database_helper.dart';
import 'data/datasources/activity_local_datasource.dart';
import 'data/repositories/activity_repository_impl.dart';

// Domain Layer
import 'domain/usecases/activity_usecases.dart';

// Presentation Layer
import 'presentation/providers/activity_provider.dart';
import 'presentation/pages/main_navigation_page.dart';

/// Main Entry Point
/// Aplikasi Daily Activity Tracker dengan Clean Architecture

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize locale for date formatting
  await initializeDateFormatting('id_ID', null);

  // Initialize dependencies
  final databaseHelper = DatabaseHelper();
  final activityLocalDataSource = ActivityLocalDataSource(databaseHelper);
  final activityRepository = ActivityRepositoryImpl(activityLocalDataSource);

  // Initialize use cases
  final getTodayActivitiesUseCase = GetTodayActivitiesUseCase(
    activityRepository,
  );
  final getActivitiesByDateUseCase = GetActivitiesByDateUseCase(
    activityRepository,
  );
  final getActivitiesByDateRangeUseCase = GetActivitiesByDateRangeUseCase(
    activityRepository,
  );
  final addActivityUseCase = AddActivityUseCase(activityRepository);
  final updateActivityUseCase = UpdateActivityUseCase(activityRepository);
  final deleteActivityUseCase = DeleteActivityUseCase(activityRepository);
  final completeActivityUseCase = CompleteActivityUseCase(activityRepository);
  final getDurationByCategoryUseCase = GetDurationByCategoryUseCase(
    activityRepository,
  );
  final getDurationByDayUseCase = GetDurationByDayUseCase(activityRepository);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => ActivityProvider(
            getTodayActivitiesUseCase: getTodayActivitiesUseCase,
            getActivitiesByDateUseCase: getActivitiesByDateUseCase,
            getActivitiesByDateRangeUseCase: getActivitiesByDateRangeUseCase,
            addActivityUseCase: addActivityUseCase,
            updateActivityUseCase: updateActivityUseCase,
            deleteActivityUseCase: deleteActivityUseCase,
            completeActivityUseCase: completeActivityUseCase,
            getDurationByCategoryUseCase: getDurationByCategoryUseCase,
            getDurationByDayUseCase: getDurationByDayUseCase,
          ),
        ),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Daily Activity Tracker',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const MainNavigationPage(),
    );
  }
}
