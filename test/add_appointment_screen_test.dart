import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:project/providers/appointment_provider.dart';
import 'package:project/providers/auth_provider.dart';
import 'package:project/screens/add_appointment_screen.dart';
import 'package:project/services/notifications.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  // Avoid touching the notifications plugin while running widget tests.
  NotificationsService.testMode = true;

  Widget buildTestApp() {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) {
          final ap = AppointmentProvider();
          // Seed a couple doctors to populate the dropdown.
          ap.addDoctor(
            id: 'd1',
            name: 'Dr. Ahmed',
            specialty: 'Cardio',
            imagePath: 'assets/images/doctor_ahmed.png',
            availableWeekdays: {1, 2, 3, 4, 5},
          );
          ap.addDoctor(
            id: 'd2',
            name: 'Dr. Omar',
            specialty: 'Derm',
            imagePath: 'assets/images/doctor_omar.png',
            availableWeekdays: {2, 3, 4, 5, 6},
          );
          return ap;
        }),
        // IMPORTANT: use ChangeNotifierProvider, not Provider.value
        ChangeNotifierProvider(create: (_) {
          // Minimal login state – adjust to your AuthProvider API if needed.
          final auth = AuthProvider();
          // If your AuthProvider has a setter or method, call it here.
          // Otherwise ensure it exposes a default userId like 'u1'.
          // For example, if you added a helper:
          // auth.setTestUser('u1');
          return auth;
        }),
      ],
      child: const MaterialApp(
        home: AddAppointmentScreen(),
      ),
    );
  }

  testWidgets('Add Appointment screen opens and renders controls',
      (WidgetTester tester) async {
    await tester.pumpWidget(buildTestApp());
    await tester.pumpAndSettle();

    // Very generic expectations that should match most UIs:
    expect(find.byType(DropdownButtonFormField<String>), findsWidgets);
    expect(find.byType(TextButton), findsWidgets);
    expect(find.byType(ElevatedButton), findsWidgets);

    // If your AddAppointmentScreen has a known title:
    // expect(find.text('Add Appointment'), findsOneWidget);
  });
}
