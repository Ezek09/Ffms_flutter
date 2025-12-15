import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

// API Services
import 'api_services/api_service.dart';

// Providers
import 'provider/auth_provider.dart';
import 'provider/assignment_provider.dart';
import 'provider/pond_provider.dart';
import 'provider/task_provider.dart';
import 'provider/breeder_provider.dart';
import 'provider/fish_stock_provider.dart';
import 'provider/water_provider.dart';
import 'provider/report_provider.dart';
import 'provider/pond_supply_provider.dart';

// Screens
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/worker_task_screen.dart';
import 'screens/breeder_stocking_screen.dart';
import 'screens/add_fish_screen.dart';
import 'screens/worker_reports_screen.dart';
import 'screens/add_net_screen.dart';
import 'screens/net_list_screen.dart';
import 'screens/worker_view_reports_screen.dart';
import 'screens/water_parameters_screen.dart';
import 'screens/request_pond_supply_screen.dart'; // ⭐ ADD THIS

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final apiService = ApiService();

    return MultiProvider(
      providers: [
        Provider<ApiService>.value(value: apiService),
        ChangeNotifierProvider(
          create: (_) => AuthProvider(apiService: apiService),
        ),
        ChangeNotifierProxyProvider<AuthProvider, AssignmentProvider>(
          create: (_) => AssignmentProvider(
            apiService: apiService,
            workerId: 0,
            token: '',
          ),
          update: (_, auth, prev) => AssignmentProvider(
            apiService: apiService,
            workerId: auth.user?['id'] ?? 0,
            token: auth.token ?? '',
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => PondProvider(apiService: apiService),
        ),
        ChangeNotifierProvider(
          create: (_) => TaskProvider(apiService: apiService),
        ),
        ChangeNotifierProvider(
          create: (_) => BreederProvider(apiService: apiService),
        ),
        ChangeNotifierProvider(create: (_) => FishStockProvider()),
        ChangeNotifierProvider(
          create: (_) => WaterProvider(apiService: apiService),
        ),
        ChangeNotifierProvider(
          create: (_) => ReportProvider(apiService: apiService),
        ),
        ChangeNotifierProvider(
          create: (_) => PondSupplyProvider(),
        ), // ✅ Walang parameter
      ],
      child: MaterialApp(
        title: 'Fishpond Management',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color.fromARGB(255, 105, 71, 240),
          ),
        ),
        // Home route based on authentication state
        home: Consumer<AuthProvider>(
          builder: (context, authProvider, _) {
            final route = authProvider.getInitialRoute();
            if (route == '/dashboard') {
              return DashboardScreen(
                workerId: authProvider.user?['id'] ?? 0,
                token: authProvider.token ?? '',
              );
            }
            return const LoginScreen();
          },
        ),
        routes: {
          '/login': (context) => const LoginScreen(),
          '/register': (context) => const RegisterScreen(),
          '/dashboard': (context) {
            final args =
                ModalRoute.of(context)?.settings.arguments
                    as Map<String, dynamic>?;
            return DashboardScreen(
              workerId: args?['workerId'] ?? 0,
              token: args?['token'] ?? '',
            );
          },
          '/worker_task': (context) {
            final args =
                ModalRoute.of(context)!.settings.arguments
                    as Map<String, dynamic>;
            return WorkerTaskScreen(
              pondId: args['pondId'],
              workerId: args['workerId'],
              token: args['token'],
            );
          },
          '/breeder': (context) {
            final args =
                ModalRoute.of(context)!.settings.arguments
                    as Map<String, dynamic>;
            return BreederStockingScreen(
              pondId: args['pondId'],
              token: args['token'],
            );
          },
          '/water_parameters': (context) {
            final args =
                ModalRoute.of(context)!.settings.arguments
                    as Map<String, dynamic>;
            return WaterParametersScreen(
              pondId: args['pondId'] as int,
              pondName: args['pondName'] as String,
              token: args['token'] as String,
            );
          },
          '/add_fish': (context) {
            final args =
                ModalRoute.of(context)!.settings.arguments
                    as Map<String, dynamic>;
            return AddFishScreen(pondId: args['pondId'], token: args['token']);
          },
          '/worker_reports': (context) {
            final args =
                ModalRoute.of(context)?.settings.arguments
                    as Map<String, dynamic>?;
            return WorkerReportScreen(
              workerId: args?['workerId'] ?? 0,
              token: args?['token'] ?? '',
            );
          },
          '/add_net': (context) {
            final args =
                ModalRoute.of(context)!.settings.arguments
                    as Map<String, dynamic>;
            return AddNetScreen(
              pondId: args['pondId'] as int,
              token: args['token'] as String,
            );
          },
          '/harvest_list': (context) {
            final args =
                ModalRoute.of(context)!.settings.arguments
                    as Map<String, dynamic>;
            return HarvestListScreen(
              pondId: args['pondId'] as int,
              token: args['token'] as String,
              workerId: args['workerId'] as int,
            );
          },
          '/worker_view_reports': (context) {
            final args =
                ModalRoute.of(context)!.settings.arguments
                    as Map<String, dynamic>;
            return WorkerViewReportsScreen(
              workerId: args['workerId'] as int,
              token: args['token'] as String,
            );
          },
          // =============================
          // REQUEST POND SUPPLY SCREEN
          // =============================
          '/request_pond_supply': (context) {
            final args =
                ModalRoute.of(context)!.settings.arguments
                    as Map<String, dynamic>;

            return RequestPondSupplyScreen(
              workerId: args['workerId'] as int,
              token: args['token'] as String,
              assignedPonds:
                  args['assignedPonds']
                      as List<Map<String, dynamic>>, // ✅ FIXED
            );
          },
        },
      ),
    );
  }
}
