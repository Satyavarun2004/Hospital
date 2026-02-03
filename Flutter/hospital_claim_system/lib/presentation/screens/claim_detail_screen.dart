import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import '../providers/claims_provider.dart';
import '../../domain/models/claim_model.dart';
import '../../core/theme/app_theme.dart';

class ClaimDetailScreen extends ConsumerStatefulWidget {
  final String claimId;
  const ClaimDetailScreen({super.key, required this.claimId});

  @override
  ConsumerState<ClaimDetailScreen> createState() => _ClaimDetailScreenState();
}

class _ClaimDetailScreenState extends ConsumerState<ClaimDetailScreen> {
  final currencyFormat = NumberFormat.currency(symbol: '$');

  void _addBill(Claim claim) {
    String description = '';
    double amount = 0;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Bill Item'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              decoration: const InputDecoration(labelText: 'Description'),
              onChanged: (v) => description = v,
            ),
            const SizedBox(height: 16),
            TextField(
              decoration: const InputDecoration(labelText: 'Amount'),
              keyboardType: TextInputType.number,
              onChanged: (v) => amount = double.tryParse(v) ?? 0,
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => context.pop(), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              if (description.isNotEmpty && amount > 0) {
                final newBill = Bill(
                  id: const Uuid().v4(),
                  description: description,
                  amount: amount,
                  date: DateTime.now(),
                );
                final updatedClaim = claim.copyWith(
                  bills: [...claim.bills, newBill],
                  updatedAt: DateTime.now(),
                );
                ref.read(claimsProvider.notifier).updateClaim(updatedClaim);
                context.pop();
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  void _updateSettlement(Claim claim) {
    double settlement = claim.settlements;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Settlement Amount'),
        content: TextField(
          decoration: const InputDecoration(labelText: 'Amount Paid by Insurance'),
          keyboardType: TextInputType.number,
          controller: TextEditingController(text: settlement.toString()),
          onChanged: (v) => settlement = double.tryParse(v) ?? 0,
        ),
        actions: [
          TextButton(onPressed: () => context.pop(), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              final updatedClaim = claim.copyWith(
                settlements: settlement,
                status: settlement > 0 ? ClaimStatus.partiallySettled : claim.status,
                updatedAt: DateTime.now(),
              );
              ref.read(claimsProvider.notifier).updateClaim(updatedClaim);
              context.pop();
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _changeStatus(Claim claim, ClaimStatus newStatus) {
    // Business logic: Validation of status transitions can be added here
    final updatedClaim = claim.copyWith(status: newStatus, updatedAt: DateTime.now());
    ref.read(claimsProvider.notifier).updateClaim(updatedClaim);
  }

  @override
  Widget build(BuildContext context) {
    final claims = ref.watch(claimsProvider);
    final claim = claims.firstWhere((c) => c.id == widget.claimId, orElse: () => throw Exception('Claim not found'));

    return Scaffold(
      appBar: AppBar(
        title: Text('Claim: ${claim.claimNumber}'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () => context.push('/edit/${claim.id}'),
          ),
          IconButton(
            icon: const Icon(Icons.delete, color: Colors.white),
            onPressed: () {
              ref.read(claimsProvider.notifier).deleteClaim(claim.id);
              context.pop();
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            _buildInfoCard(claim),
            const SizedBox(height: 24),
            _buildFinancialSummary(claim),
            const SizedBox(height: 24),
            _buildBillList(claim),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard(Claim claim) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Patient & Insurance Details', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                _buildStatusDropdown(claim),
              ],
            ),
            const Divider(height: 32),
            Row(
              children: [
                _infoTile('Patient Name', claim.patientName, Icons.person),
                _infoTile('Patient ID', claim.patientId, Icons.badge),
                _infoTile('Insurance', claim.insuranceProvider, Icons.business),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoTile(String label, String value, IconData icon) {
    return Expanded(
      child: ListTile(
        leading: Icon(icon, color: AppTheme.primaryColor),
        title: Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        subtitle: Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _buildStatusDropdown(Claim claim) {
    final color = AppTheme.getStatusColor(claim.status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color),
      ),
      child: DropdownButton<ClaimStatus>(
        value: claim.status,
        underline: const SizedBox(),
        items: ClaimStatus.values.map((status) {
          return DropdownMenuItem(
            value: status,
            child: Text(status.displayName, style: TextStyle(color: AppTheme.getStatusColor(status))),
          );
        }).toList(),
        onChanged: (v) => _changeStatus(claim, v!),
      ),
    );
  }

  Widget _buildFinancialSummary(Claim claim) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Financial Summary', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                IconButton(icon: const Icon(Icons.payment), onPressed: () => _updateSettlement(claim)),
              ],
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                _priceTile('Total Bills', claim.totalBillAmount, Colors.black),
                const Icon(Icons.remove, color: Colors.grey),
                _priceTile('Advances', claim.advances, Colors.orange),
                const Icon(Icons.remove, color: Colors.grey),
                _priceTile('Settlements', claim.settlements, Colors.green),
                const VerticalDivider(),
                _priceTile('Total Pending', claim.pendingAmount, Colors.red, isBold: true),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _priceTile(String label, double amount, Color color, {bool isBold = false}) {
    return Expanded(
      child: Column(
        children: [
          Text(label, style: const TextStyle(color: Colors.grey, fontSize: 13)),
          const SizedBox(height: 4),
          Text(
            currencyFormat.format(amount),
            style: TextStyle(
              fontSize: 18,
              fontWeight: isBold ? FontWeight.bold : FontWeight.w500,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBillList(Claim claim) {
    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.all(24.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Bills & Invoices (${claim.bills.length})', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                ElevatedButton.icon(
                  onPressed: () => _addBill(claim),
                  icon: const Icon(Icons.add),
                  label: const Text('Add Bill'),
                ),
              ],
            ),
          ),
          if (claim.bills.isEmpty)
            const Padding(
              padding: EdgeInsets.all(32.0),
              child: Center(child: Text('No bills added yet', style: TextStyle(color: Colors.grey))),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: claim.bills.length,
              separatorBuilder: (context, index) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final bill = claim.bills[index];
                return ListTile(
                  leading: const CircleAvatar(child: Icon(Icons.receipt_long, size: 20)),
                  title: Text(bill.description),
                  subtitle: Text(DateFormat('MMM dd, yyyy HH:mm').format(bill.date)),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(currencyFormat.format(bill.amount), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      const SizedBox(width: 8),
                      IconButton(
                        icon: const Icon(Icons.close, color: Colors.grey, size: 20),
                        onPressed: () {
                          final updatedBills = List<Bill>.from(claim.bills)..removeAt(index);
                          ref.read(claimsProvider.notifier).updateClaim(claim.copyWith(bills: updatedBills));
                        },
                      ),
                    ],
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}
