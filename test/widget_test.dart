import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:remotecare/core/constants/app_strings.dart';
import 'package:remotecare/main.dart';
import 'package:remotecare/providers/auth_provider.dart';
import 'package:remotecare/providers/patient_provider.dart';
import 'package:remotecare/providers/reading_provider.dart';
import 'package:remotecare/providers/task_provider.dart';
import 'package:remotecare/repositories/patient_repository.dart';
import 'package:remotecare/repositories/reading_repository.dart';
import 'package:remotecare/repositories/task_repository.dart';
import 'package:remotecare/services/auth_service.dart';
import 'package:remotecare/services/storage_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('RemoteCare app loads and renders splash branding', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final storageService = await StorageService.init();
    final authService = AuthService(storageService);
    final patientRepo = PatientRepository(storageService);
    final readingRepo = ReadingRepository(storageService);
    final taskRepo = TaskRepository(storageService);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => AuthProvider(authService)),
          ChangeNotifierProvider(create: (_) => PatientProvider(patientRepo)),
          ChangeNotifierProvider(create: (_) => ReadingProvider(readingRepo, patientRepo)),
          ChangeNotifierProvider(create: (_) => TaskProvider(taskRepo)),
        ],
        child: const RemoteCareApp(),
      ),
    );

    // Verify brand name rendered on Splash screen
    expect(find.text(AppStrings.appName), findsOneWidget);
    expect(find.text(AppStrings.appTagline), findsOneWidget);

    // Advance splash screen timer to settle transitions into Login Screen
    await tester.pump(const Duration(milliseconds: 2500));
    await tester.pump(const Duration(milliseconds: 600));

    // Verify that the login portal loads
    expect(find.text('SELECT CARE PERSONA'), findsOneWidget);
  });
}
