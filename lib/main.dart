import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'blocs/resource/resource_bloc.dart';
import 'blocs/resource/resource_event.dart';
import 'blocs/project/project_bloc.dart';
import 'blocs/project/project_event.dart';
import 'blocs/allocation/allocation_bloc.dart';
import 'blocs/allocation/allocation_event.dart';
import 'core/theme/app_theme.dart';
import 'data/repositories/mock_data_repository.dart';
import 'screens/splash/splash_screen.dart';

void main() {
  runApp(const EManageApp());
}

class EManageApp extends StatelessWidget {
  const EManageApp({super.key});

  @override
  Widget build(BuildContext context) {
    final repository = MockDataRepository();

    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<MockDataRepository>(
          create: (_) => repository,
        ),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider<ResourceBloc>(
            create: (_) => ResourceBloc(repository: repository)
              ..add(const LoadResources()),
          ),
          BlocProvider<ProjectBloc>(
            create: (_) => ProjectBloc(repository: repository)
              ..add(const LoadProjects()),
          ),
          BlocProvider<AllocationBloc>(
            create: (_) => AllocationBloc(repository: repository)
              ..add(const LoadAllocations()),
          ),
        ],
        child: MaterialApp(
          title: 'eManage – Resource Management',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          home: const SplashScreen(),
        ),
      ),
    );
  }
}
