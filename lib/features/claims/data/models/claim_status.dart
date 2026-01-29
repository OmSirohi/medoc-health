import 'package:hive/hive.dart';

part 'claim_status.g.dart';

@HiveType(typeId: 4)
enum ClaimStatus {
  @HiveField(0)
  draft('Draft', 'gray'),
  
  @HiveField(1)
  submitted('Submitted', 'blue'),
  
  @HiveField(2)
  approved('Approved', 'green'),
  
  @HiveField(3)
  rejected('Rejected', 'red'),
  
  @HiveField(4)
  partiallySettled('Partially Settled', 'orange');

  final String displayName;
  final String colorName;
  
  const ClaimStatus(this.displayName, this.colorName);
  
  bool get isDraft => this == ClaimStatus.draft;
  bool get isSubmitted => this == ClaimStatus.submitted;
  bool get isApproved => this == ClaimStatus.approved;
  bool get isRejected => this == ClaimStatus.rejected;
  bool get isPartiallySettled => this == ClaimStatus.partiallySettled;
  
  bool get canEdit => this == ClaimStatus.draft;
  bool get canSubmit => this == ClaimStatus.draft;
  bool get canApprove => this == ClaimStatus.submitted;
  bool get canReject => this == ClaimStatus.submitted;
  bool get canAddSettlement => this == ClaimStatus.approved || this == ClaimStatus.partiallySettled;
  bool get isTerminal => this == ClaimStatus.rejected;
}
