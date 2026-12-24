import 'dart:ui';

import 'package:year_dots/domain/logic/date_logic.dart';

/// A birthday, holiday or other date shown in its own colour.
class SpecialDay {
  final String name;
  final DateTime date;
  final bool yearly;
  final Color color;

  SpecialDay({required this.name, required DateTime date, required this.yearly, required this.color})
      : date = DateLogic.dateOnly(date);

  Map<String, dynamic> toJson() => {
        'name': name,
        'date': DateLogic.format(date),
        'yearly': yearly,
        'color': color.toARGB32(),
      };

  factory SpecialDay.fromJson(Map<String, dynamic> json) => SpecialDay(
        name: json['name'] as String,
        date: DateTime.parse(json['date'] as String),
        yearly: json['yearly'] as bool,
        color: Color(json['color'] as int),
      );
}
