import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/claim_model.dart';
import '../../data/models/claim_status.dart';
import '../../data/repositories/claim_repository.dart';

// Repository provider
final claimRepositoryProvider = Provider<ClaimRepository>((ref) {
  return ClaimRepository();
});

// All claims list provider
final claimsListProvider = FutureProvider<List<ClaimModel>>((ref) async {
  final repository = ref.watch(claimRepositoryProvider);
  return repository.getAllClaims();
});

// Single claim provider
final claimDetailProvider = FutureProvider.family<ClaimModel?, String>((ref, claimId) async {
  final repository = ref.watch(claimRepositoryProvider);
  return repository.getClaimById(claimId);
});

// Search query provider
final searchQueryProvider = StateProvider<String>((ref) => '');

// Selected status filter provider
final statusFilterProvider = StateProvider<ClaimStatus?>((ref) => null);

// Filtered claims provider
final filteredClaimsProvider = FutureProvider<List<ClaimModel>>((ref) async {
  final repository = ref.watch(claimRepositoryProvider);
  final query = ref.watch(searchQueryProvider);
  final statusFilter = ref.watch(statusFilterProvider);
  
  List<ClaimModel> claims;
  
  if (query.isNotEmpty) {
    claims = await repository.searchClaims(query);
  } else {
    claims = await repository.getAllClaims();
  }
  
  if (statusFilter != null) {
    claims = claims.where((c) => c.status == statusFilter).toList();
  }
  
  return claims;
});

// Dashboard stats provider
// Dashboard stats provider
final dashboardStatsProvider = Provider<Map<String, dynamic>>((ref) {
  // Watch claimsListProvider to trigger updates when claims change
  ref.watch(claimsListProvider);
  
  final repository = ref.watch(claimRepositoryProvider);
  final statusCounts = repository.getStatusCounts();
  
  return {
    'total': repository.totalClaims,
    'draft': statusCounts[ClaimStatus.draft] ?? 0,
    'submitted': statusCounts[ClaimStatus.submitted] ?? 0,
    'approved': statusCounts[ClaimStatus.approved] ?? 0,
    'rejected': statusCounts[ClaimStatus.rejected] ?? 0,
    'partiallySettled': statusCounts[ClaimStatus.partiallySettled] ?? 0,
  };
});

// Claims notifier for mutations
class ClaimsNotifier extends StateNotifier<AsyncValue<List<ClaimModel>>> {
  final ClaimRepository _repository;
  final Ref _ref;

  ClaimsNotifier(this._repository, this._ref) : super(const AsyncValue.loading()) {
    _loadClaims();
  }

  Future<void> _loadClaims() async {
    state = const AsyncValue.loading();
    try {
      final claims = await _repository.getAllClaims();
      state = AsyncValue.data(claims);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> refresh() async {
    await _loadClaims();
    _ref.invalidate(claimsListProvider);
    _ref.invalidate(filteredClaimsProvider);
  }

  Future<ClaimModel> createClaim() async {
    final claim = await _repository.createClaim();
    await refresh();
    return claim;
  }

  Future<void> saveClaim(ClaimModel claim) async {
    await _repository.saveClaim(claim);
    await refresh();
  }

  Future<ClaimModel> submitClaim(ClaimModel claim) async {
    final updated = await _repository.submitClaim(claim);
    await refresh();
    return updated;
  }

  Future<ClaimModel> approveClaim(ClaimModel claim) async {
    final updated = await _repository.approveClaim(claim);
    await refresh();
    return updated;
  }

  Future<ClaimModel> rejectClaim(ClaimModel claim, String reason) async {
    final updated = await _repository.rejectClaim(claim, reason);
    await refresh();
    return updated;
  }

  Future<ClaimModel> addSettlement(ClaimModel claim, double amount, String? remark) async {
    final updated = await _repository.addSettlement(claim, amount, remark);
    await refresh();
    return updated;
  }

  Future<void> deleteClaim(String claimId) async {
    await _repository.deleteClaim(claimId);
    await refresh();
  }
}

final claimsNotifierProvider = StateNotifierProvider<ClaimsNotifier, AsyncValue<List<ClaimModel>>>((ref) {
  final repository = ref.watch(claimRepositoryProvider);
  return ClaimsNotifier(repository, ref);
});
