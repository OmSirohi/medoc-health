import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/theme.dart';
import '../../../../common/utils/validators.dart';
import '../../../../common/widgets/confirm_dialog.dart';
import '../../../../common/widgets/responsive_layout.dart';
import '../../../../common/widgets/status_badge.dart';
import '../../data/models/claim_model.dart';
import '../../data/models/bill_model.dart';
import '../../data/models/advance_model.dart';
import '../../data/repositories/claim_repository.dart';
import '../controllers/claims_providers.dart';
import '../widgets/totals_panel.dart';
import '../widgets/bill_list_item.dart';
import '../widgets/advance_list_item.dart';
import '../widgets/settlement_list_item.dart';
import '../widgets/add_bill_dialog.dart';
import '../widgets/add_advance_dialog.dart';
import '../widgets/add_settlement_dialog.dart';
import '../widgets/reject_reason_dialog.dart';

class ClaimFormPage extends ConsumerStatefulWidget {
  final String? claimId;

  const ClaimFormPage({super.key, this.claimId});

  @override
  ConsumerState<ClaimFormPage> createState() => _ClaimFormPageState();
}

class _ClaimFormPageState extends ConsumerState<ClaimFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _repository = ClaimRepository();
  
  late TextEditingController _patientNameController;
  late TextEditingController _patientIdController;
  late TextEditingController _hospitalNameController;
  late TextEditingController _insuranceProviderController;
  late TextEditingController _notesController;
  
  DateTime _dateOfAdmission = DateTime.now();
  DateTime? _dateOfDischarge;
  
  ClaimModel? _claim;
  List<BillModel> _bills = [];
  List<AdvanceModel> _advances = [];
  
  bool _isLoading = true;
  bool _isSaving = false;
  bool get _isNew => widget.claimId == null;

  @override
  void initState() {
    super.initState();
    _patientNameController = TextEditingController();
    _patientIdController = TextEditingController();
    _hospitalNameController = TextEditingController();
    _insuranceProviderController = TextEditingController();
    _notesController = TextEditingController();
    _loadClaim();
  }

  @override
  void dispose() {
    _patientNameController.dispose();
    _patientIdController.dispose();
    _hospitalNameController.dispose();
    _insuranceProviderController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _loadClaim() async {
    if (_isNew) {
      // Create new claim
      final claim = await _repository.createClaim();
      setState(() {
        _claim = claim;
        _bills = List.from(claim.bills);
        _advances = List.from(claim.advances);
        _dateOfAdmission = claim.dateOfAdmission;
        _isLoading = false;
      });
    } else {
      // Load existing claim
      final claim = await _repository.getClaimById(widget.claimId!);
      if (claim != null) {
        setState(() {
          _claim = claim;
          _patientNameController.text = claim.patientName;
          _patientIdController.text = claim.patientId;
          _hospitalNameController.text = claim.hospitalName;
          _insuranceProviderController.text = claim.insuranceProvider;
          _notesController.text = claim.notes ?? '';
          _dateOfAdmission = claim.dateOfAdmission;
          _dateOfDischarge = claim.dateOfDischarge;
          _bills = List.from(claim.bills);
          _advances = List.from(claim.advances);
          _isLoading = false;
        });
      } else {
        if (mounted) {
          showErrorSnackbar(context, 'Claim not found');
          context.go('/');
        }
      }
    }
  }

  ClaimModel _buildClaim() {
    return _claim!.copyWith(
      patientName: _patientNameController.text.trim(),
      patientId: _patientIdController.text.trim(),
      hospitalName: _hospitalNameController.text.trim(),
      insuranceProvider: _insuranceProviderController.text.trim(),
      dateOfAdmission: _dateOfAdmission,
      dateOfDischarge: _dateOfDischarge,
      notes: _notesController.text.trim().isEmpty ? null : _notesController.text.trim(),
      bills: _bills,
      advances: _advances,
      updatedAt: DateTime.now(),
    );
  }

  Future<void> _saveDraft() async {
    if (_claim == null) return;
    
    setState(() => _isSaving = true);
    try {
      await _repository.saveClaim(_buildClaim());
      ref.read(claimsNotifierProvider.notifier).refresh();
      
      if (mounted) {
        showSuccessSnackbar(context, 'Draft saved successfully');
        if (_isNew) {
          context.go('/claims/${_claim!.claimId}/edit');
        }
      }
    } catch (e) {
      if (mounted) {
        showErrorSnackbar(context, 'Error saving draft: $e');
      }
    } finally {
      setState(() => _isSaving = false);
    }
  }

  Future<void> _submitClaim() async {
    if (_claim == null) return;
    
    // First save the form data
    final updatedClaim = _buildClaim();
    
    // Validate
    final error = updatedClaim.validateForSubmit();
    if (error != null) {
      showErrorSnackbar(context, error);
      return;
    }
    
    final confirmed = await showConfirmDialog(
      context: context,
      title: 'Submit Claim',
      message: 'Are you sure you want to submit this claim? Once submitted, the claim cannot be edited.',
      confirmText: 'Submit',
    );
    
    if (!confirmed) return;
    
    setState(() => _isSaving = true);
    try {
      await _repository.saveClaim(updatedClaim);
      await _repository.submitClaim(updatedClaim);
      ref.read(claimsNotifierProvider.notifier).refresh();
      
      if (mounted) {
        showSuccessSnackbar(context, 'Claim submitted successfully');
        context.go('/claims/${_claim!.claimId}');
      }
    } catch (e) {
      if (mounted) {
        showErrorSnackbar(context, 'Error submitting claim: $e');
      }
    } finally {
      setState(() => _isSaving = false);
    }
  }

  Future<void> _approveClaim() async {
    if (_claim == null) return;
    
    final confirmed = await showConfirmDialog(
      context: context,
      title: 'Approve Claim',
      message: 'Are you sure you want to approve this claim?',
      confirmText: 'Approve',
      confirmColor: AppTheme.approvedColor,
    );
    
    if (!confirmed) return;
    
    setState(() => _isSaving = true);
    try {
      final updated = await _repository.approveClaim(_claim!);
      ref.read(claimsNotifierProvider.notifier).refresh();
      
      if (mounted) {
        showSuccessSnackbar(context, 'Claim approved successfully');
        context.go('/claims/${updated.claimId}');
      }
    } catch (e) {
      if (mounted) {
        showErrorSnackbar(context, 'Error approving claim: $e');
      }
    } finally {
      setState(() => _isSaving = false);
    }
  }

  Future<void> _rejectClaim() async {
    if (_claim == null) return;
    
    showDialog(
      context: context,
      builder: (context) => RejectReasonDialog(
        onReject: (reason) async {
          setState(() => _isSaving = true);
          try {
            final updated = await _repository.rejectClaim(_claim!, reason);
            ref.read(claimsNotifierProvider.notifier).refresh();
            
            if (mounted) {
              showSuccessSnackbar(context, 'Claim rejected');
              context.go('/claims/${updated.claimId}');
            }
          } catch (e) {
            if (mounted) {
              showErrorSnackbar(context, 'Error rejecting claim: $e');
            }
          } finally {
            setState(() => _isSaving = false);
          }
        },
      ),
    );
  }

  Future<void> _addSettlement() async {
    if (_claim == null || _claim!.pendingAmount <= 0) return;
    
    showDialog(
      context: context,
      builder: (context) => AddSettlementDialog(
        maxAmount: _claim!.pendingAmount,
        onSave: (amount, remark) async {
          setState(() => _isSaving = true);
          try {
            final updated = await _repository.addSettlement(_claim!, amount, remark);
            ref.read(claimsNotifierProvider.notifier).refresh();
            
            setState(() {
              _claim = updated;
            });
            
            if (mounted) {
              showSuccessSnackbar(context, 'Settlement added successfully');
            }
          } catch (e) {
            if (mounted) {
              showErrorSnackbar(context, 'Error adding settlement: $e');
            }
          } finally {
            setState(() => _isSaving = false);
          }
        },
      ),
    );
  }

  void _addBill() {
    showDialog(
      context: context,
      builder: (context) => AddBillDialog(
        onSave: (bill) {
          setState(() {
            _bills.add(bill);
          });
        },
      ),
    );
  }

  void _editBill(BillModel bill) {
    showDialog(
      context: context,
      builder: (context) => AddBillDialog(
        existingBill: bill,
        onSave: (updatedBill) {
          setState(() {
            final index = _bills.indexWhere((b) => b.billId == bill.billId);
            if (index >= 0) {
              _bills[index] = updatedBill;
            }
          });
        },
      ),
    );
  }

  void _deleteBill(String billId) async {
    final confirmed = await showConfirmDialog(
      context: context,
      title: 'Delete Bill',
      message: 'Are you sure you want to delete this bill?',
      confirmText: 'Delete',
      isDangerous: true,
    );
    
    if (confirmed) {
      setState(() {
        _bills.removeWhere((b) => b.billId == billId);
      });
    }
  }

  void _addAdvance() {
    showDialog(
      context: context,
      builder: (context) => AddAdvanceDialog(
        onSave: (advance) {
          setState(() {
            _advances.add(advance);
          });
        },
      ),
    );
  }

  void _deleteAdvance(String advanceId) async {
    final confirmed = await showConfirmDialog(
      context: context,
      title: 'Delete Advance',
      message: 'Are you sure you want to delete this advance payment?',
      confirmText: 'Delete',
      isDangerous: true,
    );
    
    if (confirmed) {
      setState(() {
        _advances.removeWhere((a) => a.advanceId == advanceId);
      });
    }
  }

  Future<void> _selectAdmissionDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dateOfAdmission,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 30)),
    );
    if (picked != null) {
      setState(() => _dateOfAdmission = picked);
    }
  }

  Future<void> _selectDischargeDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dateOfDischarge ?? DateTime.now(),
      firstDate: _dateOfAdmission,
      lastDate: DateTime.now().add(const Duration(days: 30)),
    );
    if (picked != null) {
      setState(() => _dateOfDischarge = picked);
    }
  }

  double get _totalBillAmount => _bills.fold(0.0, (sum, b) => sum + b.amount);
  double get _totalAdvanceAmount => _advances.fold(0.0, (sum, a) => sum + a.amount);
  double get _totalSettlementAmount => _claim?.totalSettlementAmount ?? 0;
  double get _pendingAmount => _totalBillAmount - (_totalAdvanceAmount + _totalSettlementAmount);

  bool get _canEdit => _claim?.status.canEdit ?? true;
  bool get _canSubmit => _claim?.status.canSubmit ?? false;
  bool get _canApprove => _claim?.status.canApprove ?? false;
  bool get _canReject => _claim?.status.canReject ?? false;
  bool get _canAddSettlement => _claim?.status.canAddSettlement ?? false;

  @override
  Widget build(BuildContext context) {
    final isDesktop = ResponsiveLayout.isDesktop(context);
    
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      backgroundColor: AppTheme.surfaceColor,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            if (_canEdit && _claim != null) {
              showConfirmDialog(
                context: context,
                title: 'Unsaved Changes',
                message: 'You have unsaved changes. Do you want to save before leaving?',
                confirmText: 'Save & Exit',
                cancelText: 'Discard',
              ).then((save) {
                if (save) {
                  _saveDraft().then((_) => context.go('/'));
                } else {
                  context.go('/');
                }
              });
            } else {
              context.go('/');
            }
          },
        ),
        title: Text(_isNew ? 'New Claim' : 'Edit Claim'),
        actions: [
          if (_claim != null)
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: StatusBadge(status: _claim!.status),
            ),
        ],
      ),
      body: isDesktop 
        ? _buildDesktopLayout()
        : _buildMobileLayout(),
      bottomNavigationBar: _buildActionBar(),
    );
  }

  Widget _buildDesktopLayout() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 2,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(32),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildPatientInfoSection(),
                  const SizedBox(height: 32),
                  _buildBillsSection(),
                  const SizedBox(height: 32),
                  _buildAdvancesSection(),
                  if (_canAddSettlement) ...[
                    const SizedBox(height: 32),
                    _buildSettlementsSection(),
                  ],
                ],
              ),
            ),
          ),
        ),
        Container(
          width: 380,
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              TotalsPanel(
                totalBillAmount: _totalBillAmount,
                totalAdvanceAmount: _totalAdvanceAmount,
                totalSettlementAmount: _totalSettlementAmount,
                pendingAmount: _pendingAmount,
                isSticky: true,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMobileLayout() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TotalsPanel(
              totalBillAmount: _totalBillAmount,
              totalAdvanceAmount: _totalAdvanceAmount,
              totalSettlementAmount: _totalSettlementAmount,
              pendingAmount: _pendingAmount,
            ),
            const SizedBox(height: 24),
            _buildPatientInfoSection(),
            const SizedBox(height: 24),
            _buildBillsSection(),
            const SizedBox(height: 24),
            _buildAdvancesSection(),
            if (_canAddSettlement) ...[
              const SizedBox(height: 24),
              _buildSettlementsSection(),
            ],
            const SizedBox(height: 100), // Space for bottom bar
          ],
        ),
      ),
    );
  }

  Widget _buildPatientInfoSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.person_outline, color: AppTheme.primaryColor),
              SizedBox(width: 8),
              Text(
                'Patient & Hospital Information',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          TextFormField(
            controller: _patientNameController,
            decoration: const InputDecoration(
              labelText: 'Patient Name *',
              prefixIcon: Icon(Icons.person_outline),
            ),
            enabled: _canEdit,
            textCapitalization: TextCapitalization.words,
            validator: (v) => Validators.required(v, 'Patient name'),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _patientIdController,
            decoration: const InputDecoration(
              labelText: 'Patient ID (UHID) *',
              prefixIcon: Icon(Icons.badge_outlined),
            ),
            enabled: _canEdit,
            textCapitalization: TextCapitalization.characters,
            validator: (v) => Validators.uhid(v),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _hospitalNameController,
            decoration: const InputDecoration(
              labelText: 'Hospital Name *',
              prefixIcon: Icon(Icons.local_hospital_outlined),
            ),
            enabled: _canEdit,
            textCapitalization: TextCapitalization.words,
            validator: (v) => Validators.required(v, 'Hospital name'),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _insuranceProviderController,
            decoration: const InputDecoration(
              labelText: 'Insurance Provider',
              prefixIcon: Icon(Icons.health_and_safety_outlined),
            ),
            enabled: _canEdit,
            textCapitalization: TextCapitalization.words,
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: InkWell(
                  onTap: _canEdit ? _selectAdmissionDate : null,
                  borderRadius: BorderRadius.circular(12),
                  child: InputDecorator(
                    decoration: const InputDecoration(
                      labelText: 'Date of Admission',
                      prefixIcon: Icon(Icons.calendar_today_outlined),
                    ),
                    child: Text(
                      '${_dateOfAdmission.day}/${_dateOfAdmission.month}/${_dateOfAdmission.year}',
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: InkWell(
                  onTap: _canEdit ? _selectDischargeDate : null,
                  borderRadius: BorderRadius.circular(12),
                  child: InputDecorator(
                    decoration: InputDecoration(
                      labelText: 'Date of Discharge',
                      prefixIcon: const Icon(Icons.exit_to_app_outlined),
                      suffixIcon: _dateOfDischarge != null && _canEdit
                        ? IconButton(
                            icon: const Icon(Icons.clear, size: 18),
                            onPressed: () => setState(() => _dateOfDischarge = null),
                          )
                        : null,
                    ),
                    child: Text(
                      _dateOfDischarge != null
                        ? '${_dateOfDischarge!.day}/${_dateOfDischarge!.month}/${_dateOfDischarge!.year}'
                        : 'Not set',
                      style: _dateOfDischarge == null
                        ? const TextStyle(color: AppTheme.textMuted)
                        : null,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _notesController,
            decoration: const InputDecoration(
              labelText: 'Notes (Optional)',
              prefixIcon: Icon(Icons.note_outlined),
              alignLabelWithHint: true,
            ),
            enabled: _canEdit,
            maxLines: 3,
          ),
        ],
      ),
    );
  }

  Widget _buildBillsSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.receipt_outlined, color: AppTheme.primaryColor),
                  const SizedBox(width: 8),
                  const Text(
                    'Bills',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppTheme.surfaceColor,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${_bills.length}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
              if (_canEdit)
                ElevatedButton.icon(
                  onPressed: _addBill,
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Add Bill'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          if (_bills.isEmpty)
            Container(
              padding: const EdgeInsets.all(32),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppTheme.surfaceColor,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey[300]!, style: BorderStyle.solid),
              ),
              child: Column(
                children: [
                  Icon(Icons.receipt_long, size: 48, color: Colors.grey[400]),
                  const SizedBox(height: 12),
                  const Text(
                    'No bills added yet',
                    style: TextStyle(color: AppTheme.textMuted),
                  ),
                  if (_canEdit) ...[
                    const SizedBox(height: 8),
                    TextButton.icon(
                      onPressed: _addBill,
                      icon: const Icon(Icons.add, size: 18),
                      label: const Text('Add your first bill'),
                    ),
                  ],
                ],
              ),
            )
          else
            ..._bills.map((bill) => BillListItem(
              bill: bill,
              canEdit: _canEdit,
              canDelete: _canEdit,
              onEdit: () => _editBill(bill),
              onDelete: () => _deleteBill(bill.billId),
            )),
        ],
      ),
    );
  }

  Widget _buildAdvancesSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.payments_outlined, color: AppTheme.submittedColor),
                  const SizedBox(width: 8),
                  const Text(
                    'Advance Payments',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppTheme.surfaceColor,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${_advances.length}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
              if (_canEdit)
                OutlinedButton.icon(
                  onPressed: _addAdvance,
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Add Advance'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          if (_advances.isEmpty)
            Container(
              padding: const EdgeInsets.all(24),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppTheme.surfaceColor,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text(
                'No advance payments',
                style: TextStyle(color: AppTheme.textMuted),
              ),
            )
          else
            ..._advances.map((advance) => AdvanceListItem(
              advance: advance,
              canDelete: _canEdit,
              onDelete: () => _deleteAdvance(advance.advanceId),
            )),
        ],
      ),
    );
  }

  Widget _buildSettlementsSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.check_circle_outline, color: AppTheme.approvedColor),
                  const SizedBox(width: 8),
                  const Text(
                    'Settlements',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppTheme.surfaceColor,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${_claim?.settlements.length ?? 0}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
              if (_claim != null && _claim!.pendingAmount > 0)
                ElevatedButton.icon(
                  onPressed: _addSettlement,
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Add Settlement'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.approvedColor,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          if (_claim == null || _claim!.settlements.isEmpty)
            Container(
              padding: const EdgeInsets.all(24),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppTheme.surfaceColor,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text(
                'No settlements yet',
                style: TextStyle(color: AppTheme.textMuted),
              ),
            )
          else
            ..._claim!.settlements.asMap().entries.map(
              (entry) => SettlementListItem(settlement: entry.value, index: entry.key),
            ),
        ],
      ),
    );
  }

  Widget _buildActionBar() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            if (_canEdit) ...[
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _isSaving ? null : _saveDraft,
                  icon: _isSaving 
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.save_outlined),
                  label: const Text('Save Draft'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _isSaving ? null : _submitClaim,
                  icon: const Icon(Icons.send),
                  label: const Text('Submit'),
                ),
              ),
            ],
            if (_canApprove) ...[
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _isSaving ? null : _approveClaim,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.approvedColor,
                  ),
                  icon: const Icon(Icons.check_circle),
                  label: const Text('Approve'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _isSaving ? null : _rejectClaim,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.rejectedColor,
                  ),
                  icon: const Icon(Icons.cancel),
                  label: const Text('Reject'),
                ),
              ),
            ],
            if (_canAddSettlement && _claim != null && _claim!.pendingAmount > 0) ...[
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _isSaving ? null : _addSettlement,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.approvedColor,
                  ),
                  icon: const Icon(Icons.add),
                  label: const Text('Add Settlement'),
                ),
              ),
            ],
            if (_claim != null && _claim!.pendingAmount <= 0 && _canAddSettlement)
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.approvedColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.check_circle, color: AppTheme.approvedColor),
                      SizedBox(width: 8),
                      Text(
                        'Fully Settled',
                        style: TextStyle(
                          color: AppTheme.approvedColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
