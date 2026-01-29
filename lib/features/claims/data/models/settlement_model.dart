import 'package:hive/hive.dart';

part 'settlement_model.g.dart';

@HiveType(typeId: 3)
class SettlementModel extends HiveObject {
  @HiveField(0)
  final String settlementId;
  
  @HiveField(1)
  final DateTime date;
  
  @HiveField(2)
  final double amount;
  
  @HiveField(3)
  final String? remark;

  SettlementModel({
    required this.settlementId,
    required this.date,
    required this.amount,
    this.remark,
  });

  SettlementModel copyWith({
    String? settlementId,
    DateTime? date,
    double? amount,
    String? remark,
  }) {
    return SettlementModel(
      settlementId: settlementId ?? this.settlementId,
      date: date ?? this.date,
      amount: amount ?? this.amount,
      remark: remark ?? this.remark,
    );
  }

  Map<String, dynamic> toJson() => {
    'settlementId': settlementId,
    'date': date.toIso8601String(),
    'amount': amount,
    'remark': remark,
  };

  factory SettlementModel.fromJson(Map<String, dynamic> json) => SettlementModel(
    settlementId: json['settlementId'] as String,
    date: DateTime.parse(json['date'] as String),
    amount: (json['amount'] as num).toDouble(),
    remark: json['remark'] as String?,
  );
}
