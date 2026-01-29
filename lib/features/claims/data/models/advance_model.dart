import 'package:hive/hive.dart';

part 'advance_model.g.dart';

@HiveType(typeId: 2)
class AdvanceModel extends HiveObject {
  @HiveField(0)
  final String advanceId;
  
  @HiveField(1)
  final DateTime date;
  
  @HiveField(2)
  final double amount;

  AdvanceModel({
    required this.advanceId,
    required this.date,
    required this.amount,
  });

  AdvanceModel copyWith({
    String? advanceId,
    DateTime? date,
    double? amount,
  }) {
    return AdvanceModel(
      advanceId: advanceId ?? this.advanceId,
      date: date ?? this.date,
      amount: amount ?? this.amount,
    );
  }

  Map<String, dynamic> toJson() => {
    'advanceId': advanceId,
    'date': date.toIso8601String(),
    'amount': amount,
  };

  factory AdvanceModel.fromJson(Map<String, dynamic> json) => AdvanceModel(
    advanceId: json['advanceId'] as String,
    date: DateTime.parse(json['date'] as String),
    amount: (json['amount'] as num).toDouble(),
  );
}
