import 'package:flutter/material.dart';
import '../../../../app/theme.dart';
import '../../../../common/utils/formatters.dart';

class TotalsPanel extends StatelessWidget {
  final double totalBillAmount;
  final double totalAdvanceAmount;
  final double totalSettlementAmount;
  final double pendingAmount;
  final bool isSticky;

  const TotalsPanel({
    super.key,
    required this.totalBillAmount,
    required this.totalAdvanceAmount,
    required this.totalSettlementAmount,
    required this.pendingAmount,
    this.isSticky = false,
  });

  @override
  Widget build(BuildContext context) {
    final isNegative = pendingAmount < 0;
    final pendingColor = isNegative 
        ? AppTheme.rejectedColor 
        : pendingAmount == 0 
            ? AppTheme.approvedColor 
            : AppTheme.partiallySettledColor;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppTheme.primaryColor,
            AppTheme.primaryDark,
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primaryColor.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.receipt_long,
                  color: Colors.white,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              const Text(
                'Claim Summary',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          _buildSummaryRow(
            'Total Bills',
            totalBillAmount,
            Icons.description_outlined,
          ),
          const Divider(color: Colors.white24, height: 24),
          _buildSummaryRow(
            'Total Advances',
            totalAdvanceAmount,
            Icons.payments_outlined,
            isSubtraction: true,
          ),
          const Divider(color: Colors.white24, height: 24),
          _buildSummaryRow(
            'Total Settlements',
            totalSettlementAmount,
            Icons.check_circle_outline,
            isSubtraction: true,
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      pendingAmount == 0 ? 'Fully Settled' : 'Pending Amount',
                      style: const TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      Formatters.currency(pendingAmount.abs()),
                      style: TextStyle(
                        color: pendingColor,
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: pendingColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    pendingAmount == 0 
                        ? Icons.check_circle 
                        : Icons.pending_actions,
                    color: pendingColor,
                    size: 28,
                  ),
                ),
              ],
            ),
          ),
          if (isNegative) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.warning_amber_rounded,
                    color: Colors.amber[300],
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      'Over-settled! Please verify amounts.',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSummaryRow(String label, double amount, IconData icon, {bool isSubtraction = false}) {
    return Row(
      children: [
        Icon(
          icon,
          color: Colors.white70,
          size: 20,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 14,
            ),
          ),
        ),
        Text(
          '${isSubtraction ? "- " : ""}${Formatters.currency(amount)}',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
