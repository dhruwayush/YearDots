import 'package:year_dots/domain/logic/date_logic.dart';

/// A date range the user picked, drawn as one dot per day.
class Countdown {
  static const int maxDays = 1000;
  static const int maxTitleLength = 20;

  final String title;
  final DateTime start;
  final DateTime end;

  Countdown({required this.title, required DateTime start, required DateTime end})
      : start = DateLogic.dateOnly(start),
        end = DateLogic.dateOnly(end);

  int get totalDays => DateLogic.daysBetween(start, end) + 1;

  Map<String, dynamic> toJson() => {
        'title': title,
        'start': DateLogic.format(start),
        'end': DateLogic.format(end),
      };

  factory Countdown.fromJson(Map<String, dynamic> json) => Countdown(
        title: json['title'] as String,
        start: DateTime.parse(json['start'] as String),
        end: DateTime.parse(json['end'] as String),
      );
}
