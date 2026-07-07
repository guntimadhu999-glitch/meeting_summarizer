import 'package:hive/hive.dart';

part 'meeting.g.dart';

@HiveType(typeId: 0)
class Meeting extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String title;

  @HiveField(2)
  String transcript;

  @HiveField(3)
  DateTime date;

  @HiveField(4)
  List<String> summary;

  @HiveField(5)
  List<ActionItem> actionItems;

  @HiveField(6)
  List<String> keyDecisions;

  @HiveField(7)
  DateTime createdAt;

  Meeting({
    required this.id,
    required this.title,
    required this.transcript,
    required this.date,
    required this.summary,
    required this.actionItems,
    required this.keyDecisions,
    required this.createdAt,
  });
}

@HiveType(typeId: 1)
class ActionItem extends HiveObject {
  @HiveField(0)
  String task;

  @HiveField(1)
  String owner;

  @HiveField(2)
  String deadline;

  ActionItem({
    required this.task,
    required this.owner,
    required this.deadline,
  });
}
