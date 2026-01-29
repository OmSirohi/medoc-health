import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/theme.dart';
import '../../../../common/utils/formatters.dart';
import '../../../../common/widgets/status_badge.dart';
import '../../../../common/widgets/responsive_layout.dart';
import '../../data/models/claim_model.dart';
import '../controllers/claims_providers.dart';
import '../widgets/totals_panel.dart';
import '../widgets/bill_list_item.dart';
import '../widgets/advance_list_item.dart';
import '../widgets/settlement_list_item.dart';
import '../widgets/status_timeline.dart';

class ClaimDetailPage extends ConsumerWidget {
  final String claimId;

  const ClaimDetailPage({
    super.key,
    required this.claimId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final claimAsync = ref.watch(claimDetailProvider(claimId));
    final isDesktop = ResponsiveLayout.isDesktop(context);

    return Scaffold(
      backgroundColor: AppTheme.surfaceColor,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/'),
        ),
        title: const Text('Claim Details'),
        actions: [
          claimAsync.whenOrNull(
            data: (claim) {
              if (claim != null && claim.status.canEdit) {
                return TextButton.icon(
                  onPressed: () => context.go('/claims/${claim.claimId}/edit'),
                  icon: const Icon(Icons.edit),
                  label: const Text('Edit'),
                );
              }
              return null;
            },
          ) ?? const SizedBox.shrink(),
        ],
      ),
      body: claimAsync.when(
        data: (claim) {
          if (claim == null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline, size: 64, color: Colors.grey[400]),
                  const SizedBox(height: 16),
                  const Text('Claim not found'),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => context.go('/'),
                    child: const Text('Back to Dashboard'),
                  ),
                ],
              ),
            );
          }

          return isDesktop 
            ? _buildDesktopLayout(context, claim) 
            : _buildMobileLayout(context, claim);
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline, size: 64, color: Colors.red[300]),
              const SizedBox(height: 16),
              Text('Error: $error'),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDesktopLayout(BuildContext context, ClaimModel claim) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 2,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(context, claim),
                const SizedBox(height: 32),
                _buildPatientInfo(claim),
                const SizedBox(height: 32),
                _buildBillsSection(claim),
                const SizedBox(height: 32),
                _buildAdvancesSection(claim),
                const SizedBox(height: 32),
                _buildSettlementsSection(claim),
              ],
            ),
          ),
        ),
        Container(
          width: 380,
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              TotalsPanel(
                totalBillAmount: claim.totalBillAmount,
                totalAdvanceAmount: claim.totalAdvanceAmount,
                totalSettlementAmount: claim.totalSettlementAmount,
                pendingAmount: claim.pendingAmount,
                isSticky: true,
              ),
              const SizedBox(height: 24),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: AppTheme.cardShadow,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Status History',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Expanded(
                        child: SingleChildScrollView(
                          child: StatusTimeline(history: claim.statusHistory),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMobileLayout(BuildContext context, ClaimModel claim) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(context, claim),
          const SizedBox(height: 24),
          TotalsPanel(
            totalBillAmount: claim.totalBillAmount,
            totalAdvanceAmount: claim.totalAdvanceAmount,
            totalSettlementAmount: claim.totalSettlementAmount,
            pendingAmount: claim.pendingAmount,
          ),
          const SizedBox(height: 24),
          _buildPatientInfo(claim),
          const SizedBox(height: 24),
          _buildBillsSection(claim),
          const SizedBox(height: 24),
          _buildAdvancesSection(claim),
          const SizedBox(height: 24),
          _buildSettlementsSection(claim),
          const SizedBox(height: 24),
          _buildStatusHistorySection(claim),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context, ClaimModel claim) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  claim.patientName,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.numbers, size: 16, color: AppTheme.textMuted),
                    const SizedBox(width: 4),
                    Text(
                      'Claim ID: ${Formatters.claimIdShort(claim.claimId)}',
                      style: const TextStyle(
                        color: AppTheme.textSecondary,
                        fontFamily: 'monospace',
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          StatusBadge(
            status: claim.status,
            showFullySettled: claim.pendingAmount <= 0 && claim.status.isApproved,
            large: true,
          ),
        ],
      ),
    );
  }

  Widget _buildPatientInfo(ClaimModel claim) {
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
          const Text(
            'Patient & Hospital Information',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 20),
          _buildInfoRow('Patient ID (UHID)', claim.patientId, Icons.badge_outlined),
          const Divider(height: 24),
          _buildInfoRow('Hospital', claim.hospitalName, Icons.local_hospital_outlined),
          const Divider(height: 24),
          _buildInfoRow('Insurance Provider', claim.insuranceProvider, Icons.health_and_safety_outlined),
          const Divider(height: 24),
          _buildInfoRow(
            'Date of Admission', 
            Formatters.date(claim.dateOfAdmission), 
            Icons.calendar_today_outlined,
          ),
          if (claim.dateOfDischarge != null) ...[
            const Divider(height: 24),
            _buildInfoRow(
              'Date of Discharge', 
              Formatters.date(claim.dateOfDischarge!), 
              Icons.exit_to_app_outlined,
            ),
          ],
          if (claim.notes != null && claim.notes!.isNotEmpty) ...[
            const Divider(height: 24),
            _buildInfoRow('Notes', claim.notes!, Icons.note_outlined),
          ],
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, IconData icon) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: AppTheme.textMuted),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppTheme.textMuted,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBillsSection(ClaimModel claim) {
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
              const Text(
                'Bills',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                '${claim.bills.length} items',
                style: const TextStyle(
                  color: AppTheme.textMuted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (claim.bills.isEmpty)
            Container(
              padding: const EdgeInsets.all(24),
              alignment: Alignment.center,
              child: const Text(
                'No bills added',
                style: TextStyle(color: AppTheme.textMuted),
              ),
            )
          else
            ...claim.bills.map((bill) => BillListItem(bill: bill)),
        ],
      ),
    );
  }

  Widget _buildAdvancesSection(ClaimModel claim) {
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
              const Text(
                'Advance Payments',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                '${claim.advances.length} payments',
                style: const TextStyle(
                  color: AppTheme.textMuted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (claim.advances.isEmpty)
            Container(
              padding: const EdgeInsets.all(24),
              alignment: Alignment.center,
              child: const Text(
                'No advance payments',
                style: TextStyle(color: AppTheme.textMuted),
              ),
            )
          else
            ...claim.advances.map((advance) => AdvanceListItem(advance: advance)),
        ],
      ),
    );
  }

  Widget _buildSettlementsSection(ClaimModel claim) {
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
              const Text(
                'Settlements',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                '${claim.settlements.length} settlements',
                style: const TextStyle(
                  color: AppTheme.textMuted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (claim.settlements.isEmpty)
            Container(
              padding: const EdgeInsets.all(24),
              alignment: Alignment.center,
              child: const Text(
                'No settlements yet',
                style: TextStyle(color: AppTheme.textMuted),
              ),
            )
          else
            ...claim.settlements.asMap().entries.map(
              (entry) => SettlementListItem(settlement: entry.value, index: entry.key),
            ),
        ],
      ),
    );
  }

  Widget _buildStatusHistorySection(ClaimModel claim) {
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
          const Text(
            'Status History',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 20),
          StatusTimeline(history: claim.statusHistory),
        ],
      ),
    );
  }
}
