import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';
import '../models/claim_model.dart';
import '../models/bill_model.dart';
import '../models/advance_model.dart';
import '../models/settlement_model.dart';
import '../models/claim_status.dart';
import '../models/status_history_model.dart';

class ClaimRepository {
  static const String _boxName = 'claims';
  final Uuid _uuid = const Uuid();
  
  Box<ClaimModel> get _box => Hive.box<ClaimModel>(_boxName);

  // CRUD Operations
  Future<List<ClaimModel>> getAllClaims() async {
    return _box.values.toList()
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
  }

  Future<ClaimModel?> getClaimById(String claimId) async {
    try {
      return _box.values.firstWhere((claim) => claim.claimId == claimId);
    } catch (_) {
      return null;
    }
  }

  Future<ClaimModel> createClaim() async {
    final claimId = _uuid.v4();
    final claim = ClaimModel.empty(claimId);
    await _box.put(claimId, claim);
    return claim;
  }

  Future<void> saveClaim(ClaimModel claim) async {
    final updatedClaim = claim.copyWith(updatedAt: DateTime.now());
    await _box.put(claim.claimId, updatedClaim);
  }

  Future<void> deleteClaim(String claimId) async {
    await _box.delete(claimId);
  }

  // Status Operations
  Future<ClaimModel> submitClaim(ClaimModel claim) async {
    if (!claim.status.canSubmit) {
      throw Exception('Cannot submit claim with status: ${claim.status.displayName}');
    }
    
    final error = claim.validateForSubmit();
    if (error != null) {
      throw Exception(error);
    }
    
    final now = DateTime.now();
    final updatedClaim = claim.copyWith(
      status: ClaimStatus.submitted,
      updatedAt: now,
      statusHistory: [
        ...claim.statusHistory,
        StatusHistoryModel(status: ClaimStatus.submitted, timestamp: now),
      ],
    );
    
    await _box.put(claim.claimId, updatedClaim);
    return updatedClaim;
  }

  Future<ClaimModel> approveClaim(ClaimModel claim) async {
    if (!claim.status.canApprove) {
      throw Exception('Cannot approve claim with status: ${claim.status.displayName}');
    }
    
    final now = DateTime.now();
    final updatedClaim = claim.copyWith(
      status: ClaimStatus.approved,
      updatedAt: now,
      statusHistory: [
        ...claim.statusHistory,
        StatusHistoryModel(status: ClaimStatus.approved, timestamp: now),
      ],
    );
    
    await _box.put(claim.claimId, updatedClaim);
    return updatedClaim;
  }

  Future<ClaimModel> rejectClaim(ClaimModel claim, String reason) async {
    if (!claim.status.canReject) {
      throw Exception('Cannot reject claim with status: ${claim.status.displayName}');
    }
    
    final now = DateTime.now();
    final updatedClaim = claim.copyWith(
      status: ClaimStatus.rejected,
      updatedAt: now,
      statusHistory: [
        ...claim.statusHistory,
        StatusHistoryModel(
          status: ClaimStatus.rejected, 
          timestamp: now,
          reason: reason,
        ),
      ],
    );
    
    await _box.put(claim.claimId, updatedClaim);
    return updatedClaim;
  }

  Future<ClaimModel> addSettlement(ClaimModel claim, double amount, String? remark) async {
    if (!claim.status.canAddSettlement) {
      throw Exception('Cannot add settlement to claim with status: ${claim.status.displayName}');
    }
    
    if (amount <= 0) {
      throw Exception('Settlement amount must be greater than 0');
    }
    
    if (amount > claim.pendingAmount) {
      throw Exception('Settlement amount cannot exceed pending amount (₹${claim.pendingAmount.toStringAsFixed(2)})');
    }
    
    final now = DateTime.now();
    final settlement = SettlementModel(
      settlementId: _uuid.v4(),
      date: now,
      amount: amount,
      remark: remark,
    );
    
    final newSettlements = [...claim.settlements, settlement];
    final newPending = claim.totalBillAmount - 
      (claim.totalAdvanceAmount + newSettlements.fold(0.0, (sum, s) => sum + s.amount));
    
    // Determine new status
    ClaimStatus newStatus;
    if (newPending <= 0) {
      newStatus = ClaimStatus.approved; // Fully settled
    } else {
      newStatus = ClaimStatus.partiallySettled;
    }
    
    final statusHistory = [...claim.statusHistory];
    if (newStatus != claim.status) {
      statusHistory.add(StatusHistoryModel(
        status: newStatus, 
        timestamp: now,
        reason: 'Settlement added: ₹${amount.toStringAsFixed(2)}',
      ));
    }
    
    final updatedClaim = claim.copyWith(
      settlements: newSettlements,
      status: newStatus,
      updatedAt: now,
      statusHistory: statusHistory,
    );
    
    await _box.put(claim.claimId, updatedClaim);
    return updatedClaim;
  }

  // Bill Operations
  Future<ClaimModel> addBill(ClaimModel claim, BillModel bill) async {
    if (!claim.status.canEdit) {
      throw Exception('Cannot add bills to claim with status: ${claim.status.displayName}');
    }
    
    final updatedClaim = claim.copyWith(
      bills: [...claim.bills, bill],
      updatedAt: DateTime.now(),
    );
    
    await _box.put(claim.claimId, updatedClaim);
    return updatedClaim;
  }

  Future<ClaimModel> updateBill(ClaimModel claim, BillModel bill) async {
    if (!claim.status.canEdit) {
      throw Exception('Cannot update bills in claim with status: ${claim.status.displayName}');
    }
    
    final updatedBills = claim.bills.map((b) => 
      b.billId == bill.billId ? bill : b
    ).toList();
    
    final updatedClaim = claim.copyWith(
      bills: updatedBills,
      updatedAt: DateTime.now(),
    );
    
    await _box.put(claim.claimId, updatedClaim);
    return updatedClaim;
  }

  Future<ClaimModel> deleteBill(ClaimModel claim, String billId) async {
    if (!claim.status.canEdit) {
      throw Exception('Cannot delete bills from claim with status: ${claim.status.displayName}');
    }
    
    final updatedBills = claim.bills.where((b) => b.billId != billId).toList();
    
    final updatedClaim = claim.copyWith(
      bills: updatedBills,
      updatedAt: DateTime.now(),
    );
    
    await _box.put(claim.claimId, updatedClaim);
    return updatedClaim;
  }

  // Advance Operations
  Future<ClaimModel> addAdvance(ClaimModel claim, AdvanceModel advance) async {
    if (!claim.status.canEdit) {
      throw Exception('Cannot add advances to claim with status: ${claim.status.displayName}');
    }
    
    final updatedClaim = claim.copyWith(
      advances: [...claim.advances, advance],
      updatedAt: DateTime.now(),
    );
    
    await _box.put(claim.claimId, updatedClaim);
    return updatedClaim;
  }

  Future<ClaimModel> deleteAdvance(ClaimModel claim, String advanceId) async {
    if (!claim.status.canEdit) {
      throw Exception('Cannot delete advances from claim with status: ${claim.status.displayName}');
    }
    
    final updatedAdvances = claim.advances.where((a) => a.advanceId != advanceId).toList();
    
    final updatedClaim = claim.copyWith(
      advances: updatedAdvances,
      updatedAt: DateTime.now(),
    );
    
    await _box.put(claim.claimId, updatedClaim);
    return updatedClaim;
  }

  // Search and Filters
  Future<List<ClaimModel>> searchClaims(String query) async {
    if (query.isEmpty) return getAllClaims();
    
    final lowercaseQuery = query.toLowerCase();
    return _box.values.where((claim) {
      return claim.patientName.toLowerCase().contains(lowercaseQuery) ||
             claim.patientId.toLowerCase().contains(lowercaseQuery) ||
             claim.claimId.toLowerCase().contains(lowercaseQuery) ||
             claim.hospitalName.toLowerCase().contains(lowercaseQuery);
    }).toList()
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
  }

  Future<List<ClaimModel>> getClaimsByStatus(ClaimStatus status) async {
    return _box.values.where((claim) => claim.status == status).toList()
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
  }

  // Dashboard Stats
  Map<ClaimStatus, int> getStatusCounts() {
    final counts = <ClaimStatus, int>{};
    for (final status in ClaimStatus.values) {
      counts[status] = _box.values.where((c) => c.status == status).length;
    }
    return counts;
  }

  int get totalClaims => _box.length;

  // Seed Data
  Future<void> initializeSeedData() async {
    if (_box.isNotEmpty) return; // Already has data
    
    final now = DateTime.now();
    const uuid = Uuid();

    // Sample claim 1: Draft
    final claim1 = ClaimModel(
      claimId: uuid.v4(),
      patientName: 'Rajesh Kumar',
      patientId: 'UHID001234',
      hospitalName: 'Apollo Hospital',
      insuranceProvider: 'Star Health Insurance',
      dateOfAdmission: now.subtract(const Duration(days: 5)),
      dateOfDischarge: null,
      status: ClaimStatus.draft,
      bills: [
        BillModel(
          billId: uuid.v4(),
          title: 'Room Charges',
          billDate: now.subtract(const Duration(days: 4)),
          amount: 15000.00,
          category: 'Accommodation',
        ),
      ],
      advances: [
        AdvanceModel(
          advanceId: uuid.v4(),
          date: now.subtract(const Duration(days: 5)),
          amount: 10000.00,
        ),
      ],
      settlements: [],
      notes: 'Initial consultation for chest pain',
      createdAt: now.subtract(const Duration(days: 5)),
      updatedAt: now.subtract(const Duration(days: 1)),
      statusHistory: [
        StatusHistoryModel(
          status: ClaimStatus.draft,
          timestamp: now.subtract(const Duration(days: 5)),
        ),
      ],
    );

    // Sample claim 2: Submitted
    final claim2 = ClaimModel(
      claimId: uuid.v4(),
      patientName: 'Priya Sharma',
      patientId: 'UHID002345',
      hospitalName: 'Fortis Hospital',
      insuranceProvider: 'HDFC Ergo',
      dateOfAdmission: now.subtract(const Duration(days: 10)),
      dateOfDischarge: now.subtract(const Duration(days: 7)),
      status: ClaimStatus.submitted,
      bills: [
        BillModel(
          billId: uuid.v4(),
          title: 'ICU Charges',
          billDate: now.subtract(const Duration(days: 9)),
          amount: 45000.00,
          category: 'ICU',
        ),
        BillModel(
          billId: uuid.v4(),
          title: 'Pharmacy',
          billDate: now.subtract(const Duration(days: 8)),
          amount: 12000.00,
          category: 'Pharmacy',
        ),
        BillModel(
          billId: uuid.v4(),
          title: 'Doctor Consultation',
          billDate: now.subtract(const Duration(days: 7)),
          amount: 5000.00,
          category: 'Consultation',
        ),
      ],
      advances: [
        AdvanceModel(
          advanceId: uuid.v4(),
          date: now.subtract(const Duration(days: 10)),
          amount: 20000.00,
        ),
      ],
      settlements: [],
      notes: 'Post surgery recovery',
      createdAt: now.subtract(const Duration(days: 10)),
      updatedAt: now.subtract(const Duration(days: 3)),
      statusHistory: [
        StatusHistoryModel(
          status: ClaimStatus.draft,
          timestamp: now.subtract(const Duration(days: 10)),
        ),
        StatusHistoryModel(
          status: ClaimStatus.submitted,
          timestamp: now.subtract(const Duration(days: 3)),
        ),
      ],
    );

    // Sample claim 3: Approved
    final claim3 = ClaimModel(
      claimId: uuid.v4(),
      patientName: 'Amit Patel',
      patientId: 'UHID003456',
      hospitalName: 'Max Hospital',
      insuranceProvider: 'ICICI Lombard',
      dateOfAdmission: now.subtract(const Duration(days: 15)),
      dateOfDischarge: now.subtract(const Duration(days: 12)),
      status: ClaimStatus.approved,
      bills: [
        BillModel(
          billId: uuid.v4(),
          title: 'Surgery Charges',
          billDate: now.subtract(const Duration(days: 14)),
          amount: 150000.00,
          category: 'Surgery',
        ),
        BillModel(
          billId: uuid.v4(),
          title: 'Anesthesia',
          billDate: now.subtract(const Duration(days: 14)),
          amount: 25000.00,
          category: 'Surgery',
        ),
        BillModel(
          billId: uuid.v4(),
          title: 'Room Charges',
          billDate: now.subtract(const Duration(days: 12)),
          amount: 30000.00,
          category: 'Accommodation',
        ),
      ],
      advances: [
        AdvanceModel(
          advanceId: uuid.v4(),
          date: now.subtract(const Duration(days: 15)),
          amount: 50000.00,
        ),
      ],
      settlements: [],
      notes: 'Knee replacement surgery',
      createdAt: now.subtract(const Duration(days: 15)),
      updatedAt: now.subtract(const Duration(days: 2)),
      statusHistory: [
        StatusHistoryModel(
          status: ClaimStatus.draft,
          timestamp: now.subtract(const Duration(days: 15)),
        ),
        StatusHistoryModel(
          status: ClaimStatus.submitted,
          timestamp: now.subtract(const Duration(days: 5)),
        ),
        StatusHistoryModel(
          status: ClaimStatus.approved,
          timestamp: now.subtract(const Duration(days: 2)),
        ),
      ],
    );

    // Sample claim 4: Partially Settled
    final claim4 = ClaimModel(
      claimId: uuid.v4(),
      patientName: 'Sneha Reddy',
      patientId: 'UHID004567',
      hospitalName: 'Manipal Hospital',
      insuranceProvider: 'Bajaj Allianz',
      dateOfAdmission: now.subtract(const Duration(days: 20)),
      dateOfDischarge: now.subtract(const Duration(days: 17)),
      status: ClaimStatus.partiallySettled,
      bills: [
        BillModel(
          billId: uuid.v4(),
          title: 'Delivery Charges',
          billDate: now.subtract(const Duration(days: 19)),
          amount: 80000.00,
          category: 'Maternity',
        ),
        BillModel(
          billId: uuid.v4(),
          title: 'Newborn Care',
          billDate: now.subtract(const Duration(days: 18)),
          amount: 20000.00,
          category: 'Pediatric',
        ),
        BillModel(
          billId: uuid.v4(),
          title: 'Room Charges',
          billDate: now.subtract(const Duration(days: 17)),
          amount: 25000.00,
          category: 'Accommodation',
        ),
      ],
      advances: [
        AdvanceModel(
          advanceId: uuid.v4(),
          date: now.subtract(const Duration(days: 20)),
          amount: 30000.00,
        ),
      ],
      settlements: [
        SettlementModel(
          settlementId: uuid.v4(),
          date: now.subtract(const Duration(days: 5)),
          amount: 50000.00,
          remark: 'First settlement payment',
        ),
      ],
      notes: 'Normal delivery with minor complications',
      createdAt: now.subtract(const Duration(days: 20)),
      updatedAt: now.subtract(const Duration(days: 5)),
      statusHistory: [
        StatusHistoryModel(
          status: ClaimStatus.draft,
          timestamp: now.subtract(const Duration(days: 20)),
        ),
        StatusHistoryModel(
          status: ClaimStatus.submitted,
          timestamp: now.subtract(const Duration(days: 12)),
        ),
        StatusHistoryModel(
          status: ClaimStatus.approved,
          timestamp: now.subtract(const Duration(days: 8)),
        ),
        StatusHistoryModel(
          status: ClaimStatus.partiallySettled,
          timestamp: now.subtract(const Duration(days: 5)),
          reason: 'Settlement added: ₹50000.00',
        ),
      ],
    );

    // Sample claim 5: Rejected
    final claim5 = ClaimModel(
      claimId: uuid.v4(),
      patientName: 'Vikram Singh',
      patientId: 'UHID005678',
      hospitalName: 'Medanta Hospital',
      insuranceProvider: 'New India Assurance',
      dateOfAdmission: now.subtract(const Duration(days: 25)),
      dateOfDischarge: now.subtract(const Duration(days: 22)),
      status: ClaimStatus.rejected,
      bills: [
        BillModel(
          billId: uuid.v4(),
          title: 'Cosmetic Procedure',
          billDate: now.subtract(const Duration(days: 24)),
          amount: 200000.00,
          category: 'Cosmetic',
        ),
      ],
      advances: [
        AdvanceModel(
          advanceId: uuid.v4(),
          date: now.subtract(const Duration(days: 25)),
          amount: 50000.00,
        ),
      ],
      settlements: [],
      notes: 'Elective cosmetic surgery',
      createdAt: now.subtract(const Duration(days: 25)),
      updatedAt: now.subtract(const Duration(days: 10)),
      statusHistory: [
        StatusHistoryModel(
          status: ClaimStatus.draft,
          timestamp: now.subtract(const Duration(days: 25)),
        ),
        StatusHistoryModel(
          status: ClaimStatus.submitted,
          timestamp: now.subtract(const Duration(days: 15)),
        ),
        StatusHistoryModel(
          status: ClaimStatus.rejected,
          timestamp: now.subtract(const Duration(days: 10)),
          reason: 'Cosmetic procedures are not covered under the policy',
        ),
      ],
    );

    // Save all claims
    await _box.put(claim1.claimId, claim1);
    await _box.put(claim2.claimId, claim2);
    await _box.put(claim3.claimId, claim3);
    await _box.put(claim4.claimId, claim4);
    await _box.put(claim5.claimId, claim5);
  }
}
