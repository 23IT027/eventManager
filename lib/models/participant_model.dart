// lib/models/participant_model.dart
import 'package:hive/hive.dart';

part 'participant_model.g.dart';

@HiveType(typeId: 1)
class ParticipantModel extends HiveObject {
  @HiveField(0)
  late String id;

  @HiveField(1)
  late String name;

  @HiveField(2)
  late String eventId;

  @HiveField(3)
  late bool isCheckedIn;

  @HiveField(4)
  late DateTime registeredAt;

  @HiveField(5)
  DateTime? checkedInAt;

  ParticipantModel({
    required this.id,
    required this.name,
    required this.eventId,
    this.isCheckedIn = false,
    required this.registeredAt,
    this.checkedInAt,
  });
}
