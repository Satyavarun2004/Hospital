enum ClaimStatus {
  draft,
  submitted,
  approved,
  rejected,
  partiallySettled;

  String get displayName => switch (this) {
        draft => 'Draft',
        submitted => 'Submitted',
        approved => 'Approved',
        rejected => 'Rejected',
        partiallySettled => 'Partially Settled',
      };
}

class Bill {
  final String id;
  final String description;
  final double amount;
  final DateTime date;

  Bill({
    required this.id,
    required this.description,
    required this.amount,
    required this.date,
  });

  Bill copyWith({
    String? description,
    double? amount,
    DateTime? date,
  }) {
    return Bill(
      id: id,
      description: description ?? this.description,
      amount: amount ?? this.amount,
      date: date ?? this.date,
    );
  }
}

class Claim {
  final String id;
  final String patientName;
  final String patientId;
  final String insuranceProvider;
  final String claimNumber;
  final ClaimStatus status;
  final List<Bill> bills;
  final double advances;
  final double settlements;
  final DateTime createdAt;
  final DateTime updatedAt;

  Claim({
    required this.id,
    required this.patientName,
    required this.patientId,
    required this.insuranceProvider,
    required this.claimNumber,
    required this.status,
    required this.bills,
    this.advances = 0.0,
    this.settlements = 0.0,
    required this.createdAt,
    required this.updatedAt,
  });

  double get totalBillAmount =>
      bills.fold(0, (sum, item) => sum + item.amount);

  double get pendingAmount => totalBillAmount - advances - settlements;

  Claim copyWith({
    String? patientName,
    String? patientId,
    String? insuranceProvider,
    String? claimNumber,
    ClaimStatus? status,
    List<Bill>? bills,
    double? advances,
    double? settlements,
    DateTime? updatedAt,
  }) {
    return Claim(
      id: id,
      patientName: patientName ?? this.patientName,
      patientId: patientId ?? this.patientId,
      insuranceProvider: insuranceProvider ?? this.insuranceProvider,
      claimNumber: claimNumber ?? this.claimNumber,
      status: status ?? this.status,
      bills: bills ?? this.bills,
      advances: advances ?? this.advances,
      settlements: settlements ?? this.settlements,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
