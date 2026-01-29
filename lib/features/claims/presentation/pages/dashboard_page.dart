import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/theme.dart';
import '../../../../common/widgets/empty_state.dart';
import '../../../../common/widgets/responsive_layout.dart';
import '../../data/models/claim_status.dart';
import '../controllers/claims_providers.dart';
import '../widgets/summary_card.dart';
import '../widgets/claim_list_tile.dart';

class DashboardPage extends ConsumerStatefulWidget {
  const DashboardPage({super.key});

  @override
  ConsumerState<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends ConsumerState<DashboardPage> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final claims = ref.watch(filteredClaimsProvider);
    final stats = ref.watch(dashboardStatsProvider);
    final selectedStatus = ref.watch(statusFilterProvider);
    final isDesktop = ResponsiveLayout.isDesktop(context);
    
    return Scaffold(
      backgroundColor: AppTheme.surfaceColor,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(claimsListProvider);
            ref.invalidate(filteredClaimsProvider);
          },
          child: CustomScrollView(
            slivers: [
              // App Bar
              SliverToBoxAdapter(
                child: Container(
                  padding: EdgeInsets.all(isDesktop ? 32 : 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Claims Dashboard',
                                style: TextStyle(
                                  fontSize: isDesktop ? 32 : 24,
                                  fontWeight: FontWeight.w700,
                                  color: AppTheme.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 4),
                              const Text(
                                'Manage and track insurance claims',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: AppTheme.textSecondary,
                                ),
                              ),
                            ],
                          ),
                          ElevatedButton.icon(
                            onPressed: () => context.go('/claims/new'),
                            icon: const Icon(Icons.add),
                            label: Text(isDesktop ? 'Create New Claim' : 'New'),
                            style: ElevatedButton.styleFrom(
                              padding: EdgeInsets.symmetric(
                                horizontal: isDesktop ? 24 : 16,
                                vertical: 16,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              
              // Summary Cards
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: isDesktop ? 32 : 20),
                  child: isDesktop
                    ? _buildDesktopSummaryCards(stats, selectedStatus)
                    : _buildMobileSummaryCards(stats, selectedStatus),
                ),
              ),
              
              const SliverToBoxAdapter(child: SizedBox(height: 24)),
              
              // Search and Filter
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: isDesktop ? 32 : 20),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _searchController,
                          decoration: InputDecoration(
                            hintText: 'Search by patient name, ID, or hospital...',
                            prefixIcon: const Icon(Icons.search),
                            suffixIcon: _searchController.text.isNotEmpty
                              ? IconButton(
                                  icon: const Icon(Icons.clear),
                                  onPressed: () {
                                    _searchController.clear();
                                    ref.read(searchQueryProvider.notifier).state = '';
                                  },
                                )
                              : null,
                          ),
                          onChanged: (value) {
                            ref.read(searchQueryProvider.notifier).state = value;
                          },
                        ),
                      ),
                      if (selectedStatus != null) ...[
                        const SizedBox(width: 12),
                        InputChip(
                          label: Text(selectedStatus.displayName),
                          onDeleted: () {
                            ref.read(statusFilterProvider.notifier).state = null;
                          },
                          backgroundColor: _getStatusColor(selectedStatus).withOpacity(0.1),
                          deleteIconColor: _getStatusColor(selectedStatus),
                          labelStyle: TextStyle(
                            color: _getStatusColor(selectedStatus),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              
              const SliverToBoxAdapter(child: SizedBox(height: 20)),
              
              // Claims List
              claims.when(
                data: (claimsList) {
                  if (claimsList.isEmpty) {
                    return SliverFillRemaining(
                      child: EmptyState(
                        icon: Icons.receipt_long,
                        title: selectedStatus != null || _searchController.text.isNotEmpty
                            ? 'No matching claims found'
                            : 'No claims yet',
                        subtitle: selectedStatus != null || _searchController.text.isNotEmpty
                            ? 'Try adjusting your search or filters'
                            : 'Create your first claim to get started',
                        action: selectedStatus == null && _searchController.text.isEmpty
                          ? ElevatedButton.icon(
                              onPressed: () => context.go('/claims/new'),
                              icon: const Icon(Icons.add),
                              label: const Text('Create Claim'),
                            )
                          : null,
                      ),
                    );
                  }
                  
                  return SliverPadding(
                    padding: EdgeInsets.symmetric(horizontal: isDesktop ? 32 : 20),
                    sliver: isDesktop
                      ? _buildDesktopClaimsList(claimsList)
                      : _buildMobileClaimsList(claimsList),
                  );
                },
                loading: () => const SliverFillRemaining(
                  child: Center(child: CircularProgressIndicator()),
                ),
                error: (error, _) => SliverFillRemaining(
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.error_outline, size: 48, color: Colors.red[300]),
                        const SizedBox(height: 16),
                        Text('Error loading claims: $error'),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: () => ref.invalidate(filteredClaimsProvider),
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              
              const SliverToBoxAdapter(child: SizedBox(height: 32)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDesktopSummaryCards(Map<String, dynamic> stats, ClaimStatus? selectedStatus) {
    return Row(
      children: [
        Expanded(
          child: SummaryCard(
            title: 'Total Claims',
            value: stats['total'].toString(),
            icon: Icons.folder_outlined,
            color: AppTheme.primaryColor,
            isSelected: selectedStatus == null,
            onTap: () => ref.read(statusFilterProvider.notifier).state = null,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: SummaryCard(
            title: 'Draft',
            value: stats['draft'].toString(),
            icon: Icons.edit_outlined,
            color: AppTheme.draftColor,
            isSelected: selectedStatus == ClaimStatus.draft,
            onTap: () => _toggleStatusFilter(ClaimStatus.draft),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: SummaryCard(
            title: 'Submitted',
            value: stats['submitted'].toString(),
            icon: Icons.send_outlined,
            color: AppTheme.submittedColor,
            isSelected: selectedStatus == ClaimStatus.submitted,
            onTap: () => _toggleStatusFilter(ClaimStatus.submitted),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: SummaryCard(
            title: 'Approved',
            value: stats['approved'].toString(),
            icon: Icons.check_circle_outline,
            color: AppTheme.approvedColor,
            isSelected: selectedStatus == ClaimStatus.approved,
            onTap: () => _toggleStatusFilter(ClaimStatus.approved),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: SummaryCard(
            title: 'Partially Settled',
            value: stats['partiallySettled'].toString(),
            icon: Icons.hourglass_empty,
            color: AppTheme.partiallySettledColor,
            isSelected: selectedStatus == ClaimStatus.partiallySettled,
            onTap: () => _toggleStatusFilter(ClaimStatus.partiallySettled),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: SummaryCard(
            title: 'Rejected',
            value: stats['rejected'].toString(),
            icon: Icons.cancel_outlined,
            color: AppTheme.rejectedColor,
            isSelected: selectedStatus == ClaimStatus.rejected,
            onTap: () => _toggleStatusFilter(ClaimStatus.rejected),
          ),
        ),
      ],
    );
  }

  Widget _buildMobileSummaryCards(Map<String, dynamic> stats, ClaimStatus? selectedStatus) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: SummaryCard(
                title: 'Total',
                value: stats['total'].toString(),
                icon: Icons.folder_outlined,
                color: AppTheme.primaryColor,
                isSelected: selectedStatus == null,
                onTap: () => ref.read(statusFilterProvider.notifier).state = null,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: SummaryCard(
                title: 'Draft',
                value: stats['draft'].toString(),
                icon: Icons.edit_outlined,
                color: AppTheme.draftColor,
                isSelected: selectedStatus == ClaimStatus.draft,
                onTap: () => _toggleStatusFilter(ClaimStatus.draft),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: SummaryCard(
                title: 'Submitted',
                value: stats['submitted'].toString(),
                icon: Icons.send_outlined,
                color: AppTheme.submittedColor,
                isSelected: selectedStatus == ClaimStatus.submitted,
                onTap: () => _toggleStatusFilter(ClaimStatus.submitted),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: SummaryCard(
                title: 'Approved',
                value: stats['approved'].toString(),
                icon: Icons.check_circle_outline,
                color: AppTheme.approvedColor,
                isSelected: selectedStatus == ClaimStatus.approved,
                onTap: () => _toggleStatusFilter(ClaimStatus.approved),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: SummaryCard(
                title: 'Partial',
                value: stats['partiallySettled'].toString(),
                icon: Icons.hourglass_empty,
                color: AppTheme.partiallySettledColor,
                isSelected: selectedStatus == ClaimStatus.partiallySettled,
                onTap: () => _toggleStatusFilter(ClaimStatus.partiallySettled),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: SummaryCard(
                title: 'Rejected',
                value: stats['rejected'].toString(),
                icon: Icons.cancel_outlined,
                color: AppTheme.rejectedColor,
                isSelected: selectedStatus == ClaimStatus.rejected,
                onTap: () => _toggleStatusFilter(ClaimStatus.rejected),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildDesktopClaimsList(List claims) {
    return SliverGrid(
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 500,
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,
        mainAxisExtent: 200,
      ),
      delegate: SliverChildBuilderDelegate(
        (context, index) => ClaimListTile(claim: claims[index]),
        childCount: claims.length,
      ),
    );
  }

  Widget _buildMobileClaimsList(List claims) {
    return SliverList(
      delegate: SliverChildBuilderDelegate(
        (context, index) => Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: ClaimListTile(claim: claims[index]),
        ),
        childCount: claims.length,
      ),
    );
  }

  void _toggleStatusFilter(ClaimStatus status) {
    final current = ref.read(statusFilterProvider);
    if (current == status) {
      ref.read(statusFilterProvider.notifier).state = null;
    } else {
      ref.read(statusFilterProvider.notifier).state = status;
    }
  }

  Color _getStatusColor(ClaimStatus status) {
    switch (status) {
      case ClaimStatus.draft:
        return AppTheme.draftColor;
      case ClaimStatus.submitted:
        return AppTheme.submittedColor;
      case ClaimStatus.approved:
        return AppTheme.approvedColor;
      case ClaimStatus.rejected:
        return AppTheme.rejectedColor;
      case ClaimStatus.partiallySettled:
        return AppTheme.partiallySettledColor;
    }
  }
}
