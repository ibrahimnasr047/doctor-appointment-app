import 'package:hive/hive.dart';

part 'doctor.g.dart';

@HiveType(typeId: 0)
class Doctor extends HiveObject {
  @HiveField(0)
  String id;
  @HiveField(1)
  String name;
  @HiveField(2)
  String specialty;
  @HiveField(3)
  String avatarUrl;
  @HiveField(4)
  List<WorkDay> workDays;

  Doctor({
    required this.id,
    required this.name,
    required this.specialty,
    required this.avatarUrl,
    required this.workDays,
  });

  factory Doctor.fromJson(Map<String, dynamic> json) {
    return Doctor(
      id: json['id'],
      name: json['name'],
      specialty: json['specialty'],
      avatarUrl: json['avatarUrl'],
      workDays: (json['workDays'] as List)
          .map((e) => WorkDay.fromJson(e))
          .toList(),
    );
  }
}

@HiveType(typeId: 1)
class WorkDay {
  @HiveField(0)
  int weekday;
  @HiveField(1)
  List<String> slots;

  WorkDay({required this.weekday, required this.slots});

  factory WorkDay.fromJson(Map<String, dynamic> json) {
    return WorkDay(
      weekday: json['weekday'],
      slots: List<String>.from(json['slots']),
    );
  }
}