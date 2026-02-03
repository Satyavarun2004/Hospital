import 'package:uuid/uuid.dart';
import '../models/claim_model.dart';

class ClaimService {
  final List<Claim> _claims = [];
  final _uuid = const Uuid();

  List<Claim> getClaims() => List.unmodifiable(_claims);

  Claim? getClaimById(String id) {
    try {
      return _claims.firstWhere((c) => c.id == id);
    } catch (_) {
      return null;
    }
  }

  Claim createClaim({
    required String patientName,
    required String patientId,
    required String insuranceProvider,
    required String claimNumber,
  }) {
    final now = DateTime.now();
    final claim = Claim(
      id: _uuid.v4(),
      patientName: patientName,
      patientId: patientId,
      insuranceProvider: insuranceProvider,
      claimNumber: claimNumber,
      status: ClaimStatus.draft,
      bills: [],
      createdAt: now,
      updatedAt: now,
    );
    _claims.add(claim);
    return claim;
  }

  void updateClaim(Claim updatedClaim) {
    final index = _claims.indexWhere((c) => c.id == updatedClaim.id);
    if (index != -1) {
      _claims[index] = updatedClaim.copyWith(updatedAt: DateTime.now());
    }
  }

  void deleteClaim(String id) {
    _claims.removeWhere((c) => c.id == id);
  }

  // Helper method to add bills
  void addBillToClaim(String claimId, Bill bill) {
    final claim = getClaimById(claimId);
    if (claim != null) {
      final updatedBills = List<Bill>.from(claim.bills)..add(bill);
      updateClaim(claim.copyWith(bills: updatedBills));
    }
  }

  // Initialize with some mock data
  void initMockData() {
    if (_claims.isNotEmpty) return;

    final now = DateTime.now();
    final c1 = createClaim(
      patientName: "John Doe",
      patientId: "P-1001",
      insuranceProvider: "Blue Cross",
      claimNumber: "CLM-99881",
    );
    
    final b1 = Bill(id: _uuid.v4(), description: "Consultation Fee", amount: 500, date: now);
    final b2 = Bill(id: _uuid.v4(), description: "X-Ray Charge", amount: 1200, date: now);
    
    updateClaim(c1.copyWith(
      bills: [b1, b2],
      advances: 200,
      status: ClaimStatus.submitted,
    ));

    final c2 = createClaim(
      patientName: "Jane Smith",
      patientId: "P-1002",
      insuranceProvider: "Aetna",
      claimNumber: "CLM-99882",
    );
    
    updateClaim(c2.copyWith(
      bills: [Bill(id: _uuid.v4(), description: "Surgery", amount: 15000, date: now)],
      advances: 5000,
      settlements: 2000,
      status: ClaimStatus.partiallySettled,
    ));
  }
}
