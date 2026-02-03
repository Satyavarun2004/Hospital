import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/claim_model.dart';
import '../../data/services/claim_service.dart';

// Provider for the service
final claimServiceProvider = Provider((ref) => ClaimService()..initMockData());

// Notifier for the claims list
class ClaimsNotifier extends StateNotifier<List<Claim>> {
  final ClaimService _service;

  ClaimsNotifier(this._service) : super(_service.getClaims());

  void addClaim(Claim claim) {
    _service.updateClaim(claim);
    state = _service.getClaims();
  }

  void updateClaim(Claim claim) {
    _service.updateClaim(claim);
    state = _service.getClaims();
  }

  void deleteClaim(String id) {
    _service.deleteClaim(id);
    state = _service.getClaims();
  }

  void refresh() {
    state = _service.getClaims();
  }
}

// Provider for the state
final claimsProvider = StateNotifierProvider<ClaimsNotifier, List<Claim>>((ref) {
  final service = ref.watch(claimServiceProvider);
  return ClaimsNotifier(service);
});

// Helper provider for dashboard stats
final dashboardStatsProvider = Provider((ref) {
  final claims = ref.watch(claimsProvider);
  
  double totalBills = 0;
  double totalAdvances = 0;
  double totalSettlements = 0;
  double totalPending = 0;
  
  final statusCounts = <ClaimStatus, int>{};
  for (var status in ClaimStatus.values) {
    statusCounts[status] = 0;
  }

  for (var claim in claims) {
    totalBills += claim.totalBillAmount;
    totalAdvances += claim.advances;
    totalSettlements += claim.settlements;
    totalPending += claim.pendingAmount;
    statusCounts[claim.status] = (statusCounts[claim.status] ?? 0) + 1;
  }

  return {
    'totalBills': totalBills,
    'totalAdvances': totalAdvances,
    'totalSettlements': totalSettlements,
    'totalPending': totalPending,
    'statusCounts': statusCounts,
    'totalClaims': claims.length,
  };
});
