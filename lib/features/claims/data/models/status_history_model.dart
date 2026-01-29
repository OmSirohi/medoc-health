import 'package:hive/hive.dart';
import 'claim_status.dart';

part 'status_history_model.g.dart';

@HiveType(typeId: 5)
class StatusHistoryModel extends HiveObject {
  @HiveField(0)
  final ClaimStatus status;
  
  @HiveField(1)
  final DateTime timestamp;
  
  @HiveField(2)
  final String? reason;

  StatusHistoryModel({
    required this.status,
    required this.timestamp,
    this.reason,
  });

  StatusHistoryModel copyWith({
    ClaimStatus? status,
    DateTime? timestamp,
    String? reason,
  }) {
    return StatusHistoryModel(
      status: status ?? this.status,
      timestamp: timestamp ?? this.timestamp,
      reason: reason ?? this.reason,
    );
  }
}
