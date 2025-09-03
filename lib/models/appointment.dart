import 'package:hive/hive.dart';

part 'appointment.g.dart';

@HiveType(typeId: 2)
enum AppointmentStatus {
  @HiveField(0)
  pending,
  @HiveField(1)
  approved,
  @HiveField(2)
  declined,
  @HiveField(3)
  completed,
  @HiveField(4)
  canceled,
}

@HiveType(typeId: 3)
class Appointment extends HiveObject {
  @HiveField(0)
  String id;
  @HiveField(1)
  String doctorId;
  @HiveField(2)
  DateTime start;
  @HiveField(3)
  AppointmentStatus status;
  @HiveField(4)
  DateTime createdAt;
  @HiveField(5)
  String patientName;

  Appointment({
    required this.id,
    required this.doctorId,
    required this.start,
    required this.status,
    required this.createdAt,
    required this.patientName,
  });
}