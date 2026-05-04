// lib/models/event_model.dart
import 'package:hive/hive.dart';

part 'event_model.g.dart';

@HiveType(typeId: 0)
class EventModel extends HiveObject {
  @HiveField(0)
  late String id;

  @HiveField(1)
  late String name;

  @HiveField(2)
  late DateTime dateTime;

  @HiveField(3)
  late int maxCapacity;

  @HiveField(4)
  late DateTime createdAt;

  EventModel({
    required this.id,
    required this.name,
    required this.dateTime,
    required this.maxCapacity,
    required this.createdAt,
  });
}
