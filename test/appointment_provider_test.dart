import 'package:flutter_test/flutter_test.dart';
import 'package:project/providers/appointment_provider.dart';
import 'package:project/services/notifications.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // Make notifications a no-op during tests to avoid plugin channels.
  // (Your NotificationsService must declare: `static bool testMode = true/false`)
  NotificationsService.testMode = true;

  group('AppointmentProvider', () {
    late AppointmentProvider prov;

    setUp(() {
      prov = AppointmentProvider();

      // Seed one doctor using the new named parameters API.
      prov.addDoctor(
        id: 'd1',
        name: 'Dr. Test',
        specialty: 'General',
        imagePath: 'assets/images/placeholder.png',
        availableWeekdays: {1, 2, 3, 4, 5}, // Mon–Fri
      );
    });

    test('adds appointment in the future', () async {
      final start = DateTime.now().add(const Duration(hours: 2));

      final created = await prov.addAppointment(
        userId: 'u1',
        doctorId: 'd1',
        start: start,
      );

      expect(created.id.isNotEmpty, true);
      expect(created.start, start);
      expect(prov.appointments.length, 1);
    });

    test('rejects double-booking at same start for same doctor', () async {
      final start = DateTime.now().add(const Duration(hours: 2));

      await prov.addAppointment(
        userId: 'u1',
        doctorId: 'd1',
        start: start,
      );

      expect(
        () => prov.addAppointment(
          userId: 'u2',
          doctorId: 'd1',
          start: start,
        ),
        throwsA(isA<StateError>()),
      );
    });

    test('reschedule keeps createdAt and updates start', () async {
      final start = DateTime.now().add(const Duration(hours: 2));
      final created = await prov.addAppointment(
        userId: 'u1',
        doctorId: 'd1',
        start: start,
      );
      final originalCreatedAt = created.createdAt;

      final newStart = start.add(const Duration(hours: 1));
      await prov.reschedule(id: created.id, newStart: newStart);

      final updated = prov.appointments.firstWhere((a) => a.id == created.id);
      expect(updated.start, newStart);
      expect(updated.createdAt, originalCreatedAt);
    });
  });
}
