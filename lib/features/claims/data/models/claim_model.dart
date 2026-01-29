import 'package:hive/hive.dart';
import 'bill_model.dart';
import 'advance_model.dart';
import 'settlement_model.dart';
import 'claim_status.dart';
import 'status_history_model.dart';

part 'claim_model.g.dart';

@HiveType(typeId: 0)
class ClaimModel extends HiveObject {
  @HiveField(0)
  final String claimId;
  
  @HiveField(1)
  final String patientName;
  
  @HiveField(2)
  final String patientId; // UHID
  
  @HiveField(3)
  final String hospitalName;
  
  @HiveField(4)
  final String insuranceProvider;
  
  @HiveField(5)
  final DateTime dateOfAdmission;
  
  @HiveField(6)
  final DateTime? dateOfDischarge;
  
  @HiveField(7)
  final ClaimStatus status;
  
  @HiveField(8)
  final List<BillModel> bills;
  
  @HiveField(9)
  final List<AdvanceModel> advances;
  
  @HiveField(10)
  final List<SettlementModel> settlements;
  
  @HiveField(11)
  final String? notes;
  
  @HiveField(12)
  final DateTime createdAt;
  
  @HiveField(13)
  final DateTime updatedAt;
  
  @HiveField(14)
  final List<StatusHistoryModel> statusHistory;

  ClaimModel({
    required this.claimId,
    required this.patientName,
    required this.patientId,
    required this.hospitalName,
    required this.insuranceProvider,
    required this.dateOfAdmission,
    this.dateOfDischarge,
    required this.status,
    required this.bills,
    required this.advances,
    required this.settlements,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
    required this.statusHistory,
  });

  // Computed properties
  double get totalBillAmount => 
    bills.fold(0.0, (sum, bill) => sum + bill.amount);
  
  double get totalAdvanceAmount => 
    advances.fold(0.0, (sum, advance) => sum + advance.amount);
  
  double get totalSettlementAmount => 
    settlements.fold(0.0, (sum, settlement) => sum + settlement.amount);
  
  double get pendingAmount => 
    totalBillAmount - (totalAdvanceAmount + totalSettlementAmount);
  
  bool get isFullySettled => 
    status.canAddSettlement && pendingAmount <= 0;

  // Validation methods
  String? validateForSubmit() {
    final errors = <String>[];
    
    if (patientName.trim().isEmpty) {
      errors.add('Patient name is required');
    }
    if (patientId.trim().isEmpty) {
      errors.add('Patient ID (UHID) is required');
    }
    if (hospitalName.trim().isEmpty) {
      errors.add('Hospital name is required');
    }
    if (bills.isEmpty) {
      errors.add('At least one bill is required');
    }
    if (totalBillAmount <= 0) {
      errors.add('Total bill amount must be greater than 0');
    }
    
    return errors.isEmpty ? null : errors.join('\n');
  }

  ClaimModel copyWith({
    String? claimId,
    String? patientName,
    String? patientId,
    String? hospitalName,
    String? insuranceProvider,
    DateTime? dateOfAdmission,
    DateTime? dateOfDischarge,
    ClaimStatus? status,
    List<BillModel>? bills,
    List<AdvanceModel>? advances,
    List<SettlementModel>? settlements,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
    List<StatusHistoryModel>? statusHistory,
  }) {
    return ClaimModel(
      claimId: claimId ?? this.claimId,
      patientName: patientName ?? this.patientName,
      patientId: patientId ?? this.patientId,
      hospitalName: hospitalName ?? this.hospitalName,
      insuranceProvider: insuranceProvider ?? this.insuranceProvider,
      dateOfAdmission: dateOfAdmission ?? this.dateOfAdmission,
      dateOfDischarge: dateOfDischarge ?? this.dateOfDischarge,
      status: status ?? this.status,
      bills: bills ?? this.bills,
      advances: advances ?? this.advances,
      settlements: settlements ?? this.settlements,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      statusHistory: statusHistory ?? this.statusHistory,
    );
  }

  // Factory for creating a new empty claim
  factory ClaimModel.empty(String claimId) {
    final now = DateTime.now();
    return ClaimModel(
      claimId: claimId,
      patientName: '',
      patientId: '',
      hospitalName: '',
      insuranceProvider: '',
      dateOfAdmission: now,
      dateOfDischarge: null,
      status: ClaimStatus.draft,
      bills: [],
      advances: [],
      settlements: [],
      notes: null,
      createdAt: now,
      updatedAt: now,
      statusHistory: [
        StatusHistoryModel(
          status: ClaimStatus.draft,
          timestamp: now,
        ),
      ],
    );
  }
}
