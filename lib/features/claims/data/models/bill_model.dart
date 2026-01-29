import 'package:hive/hive.dart';

part 'bill_model.g.dart';

@HiveType(typeId: 1)
class BillModel extends HiveObject {
  @HiveField(0)
  final String billId;
  
  @HiveField(1)
  final String title;
  
  @HiveField(2)
  final DateTime billDate;
  
  @HiveField(3)
  final double amount;
  
  @HiveField(4)
  final String category;
  
  @HiveField(5)
  final bool isEditable;
  
  @HiveField(6)
  final String? attachmentPath;

  BillModel({
    required this.billId,
    required this.title,
    required this.billDate,
    required this.amount,
    required this.category,
    this.isEditable = true,
    this.attachmentPath,
  });

  BillModel copyWith({
    String? billId,
    String? title,
    DateTime? billDate,
    double? amount,
    String? category,
    bool? isEditable,
    String? attachmentPath,
  }) {
    return BillModel(
      billId: billId ?? this.billId,
      title: title ?? this.title,
      billDate: billDate ?? this.billDate,
      amount: amount ?? this.amount,
      category: category ?? this.category,
      isEditable: isEditable ?? this.isEditable,
      attachmentPath: attachmentPath ?? this.attachmentPath,
    );
  }

  Map<String, dynamic> toJson() => {
    'billId': billId,
    'title': title,
    'billDate': billDate.toIso8601String(),
    'amount': amount,
    'category': category,
    'isEditable': isEditable,
    'attachmentPath': attachmentPath,
  };

  factory BillModel.fromJson(Map<String, dynamic> json) => BillModel(
    billId: json['billId'] as String,
    title: json['title'] as String,
    billDate: DateTime.parse(json['billDate'] as String),
    amount: (json['amount'] as num).toDouble(),
    category: json['category'] as String,
    isEditable: json['isEditable'] as bool? ?? true,
    attachmentPath: json['attachmentPath'] as String?,
  );
}
