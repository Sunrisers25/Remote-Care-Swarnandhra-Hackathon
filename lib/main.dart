import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/theme/app_theme.dart';
import 'providers/auth_provider.dart';
import 'providers/communication_provider.dart';
import 'providers/device_provider.dart';
import 'providers/monitoring_plan_provider.dart';
import 'providers/notification_provider.dart';
import 'providers/patient_provider.dart';
import 'providers/reading_provider.dart';
import 'providers/task_provider.dart';
import 'repositories/communication_repository.dart';
import 'repositories/device_repository.dart';
import 'repositories/monitoring_plan_repository.dart';
import 'repositories/patient_repository.dart';
import 'repositories/reading_repository.dart';
import 'repositories/task_repository.dart';
import 'screens/splash/splash_screen.dart';
import 'services/audit_service.dart';
import 'services/auth_service.dart';
import 'services/consent_service.dart';
import 'services/device_simulator_service.dart';
import 'services/storage_service.dart';

import 'screens/auth/demo_login_screen.dart';

final GlobalKey<NavigatorState> appNavigatorKey = GlobalKey<NavigatorState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize local persistence & demo datasets
  final storageService = await StorageService.init();

  // Ensure clean logged-out session on cold boot (user requirement: always show login first)
  await storageService.saveCurrentUser(null);

  // Initialize repositories & services
  final authService = AuthService(storageService);
  final patientRepo = PatientRepository(storageService);
  final readingRepo = ReadingRepository(storageService);
  final taskRepo = TaskRepository(storageService);
  final monitoringPlanRepo = MonitoringPlanRepository(storageService);
  final deviceSimulator = DeviceSimulatorService();
  final deviceRepo = DeviceRepository(storageService);
  final communicationRepo = CommunicationRepository(storageService);
  final auditService = AuditService(storageService.prefs);
  final consentService = ConsentService(storageService.prefs);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider(authService)),
        ChangeNotifierProvider(create: (_) => PatientProvider(patientRepo)),
        ChangeNotifierProvider(
            create: (_) => ReadingProvider(readingRepo, patientRepo)),
        ChangeNotifierProvider(create: (_) => TaskProvider(taskRepo)),
        ChangeNotifierProvider(
            create: (_) => MonitoringPlanProvider(monitoringPlanRepo)),
        ChangeNotifierProvider(
            create: (_) => DeviceProvider(deviceRepo, deviceSimulator)),
        ChangeNotifierProvider(
            create: (_) => CommunicationProvider(communicationRepo)),
        ChangeNotifierProvider(
            create: (_) => NotificationProvider(communicationRepo)),
        Provider<AuditService>.value(value: auditService),
        Provider<ConsentService>.value(value: consentService),
      ],
      child: const RemoteCareApp(),
    ),
  );
}

class RemoteCareApp extends StatefulWidget {
  const RemoteCareApp({super.key});

  /// Set to true whenever opening system dialogs (Print, PDF download, Share sheet)
  /// so that Android pausing the activity does NOT trigger HIPAA auto-logout.
  static bool suppressNextAutoLogout = false;

  @override
  State<RemoteCareApp> createState() => _RemoteCareAppState();
}

class _RemoteCareAppState extends State<RemoteCareApp>
    with WidgetsBindingObserver {
  bool _needsLogoutOnResume = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    // Auto-logout when closing or backgrounding the application
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      if (RemoteCareApp.suppressNextAutoLogout) {
        // App was paused temporarily by a native system overlay (Print/Save PDF, Share)
        return;
      }
      final auth = context.read<AuthProvider>();
      if (auth.isAuthenticated) {
        _needsLogoutOnResume = true;
        auth.logout();
      }
    } else if (state == AppLifecycleState.resumed) {
      if (RemoteCareApp.suppressNextAutoLogout) {
        // Returned from native system overlay; reset suppression flag
        RemoteCareApp.suppressNextAutoLogout = false;
        return;
      }
      if (_needsLogoutOnResume) {
        _needsLogoutOnResume = false;
        appNavigatorKey.currentState?.pushAndRemoveUntil(
          PageRouteBuilder(
            pageBuilder: (_, _, _) => const DemoLoginScreen(),
            transitionDuration: Duration.zero,
          ),
          (route) => false,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: appNavigatorKey,
      title: 'RemoteCare',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      themeMode: ThemeMode.light,
      scrollBehavior: const AppScrollBehavior(),
      home: const SplashScreen(),
    );
  }
}
