import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../providers/claims_provider.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/models/claim_model.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final claims = ref.watch(claimsProvider);
    final stats = ref.watch(dashboardStatsProvider);
    final currencyFormat = NumberFormat.currency(symbol: '$');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Hospital Claim Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.read(claimsProvider.notifier).refresh(),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(context),
            const SizedBox(height: 32),
            _buildStatsGrid(stats, currencyFormat),
            const SizedBox(height: 40),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Recent Claims',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                TextButton.icon(
                  onPressed: () => context.push('/create'),
                  icon: const Icon(Icons.add),
                  label: const Text('New Claim'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildClaimsTable(context, claims, currencyFormat),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/create'),
        icon: const Icon(Icons.add),
        label: const Text('New Claim'),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Welcome Back',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: Colors.grey.shade600,
              ),
        ),
        Text(
          'Insurance Management System',
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: AppTheme.primaryColor,
              ),
        ),
      ],
    );
  }

  Widget _buildStatsGrid(Map<String, dynamic> stats, NumberFormat format) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final crossAxisCount = constraints.maxWidth > 900 ? 4 : (constraints.maxWidth > 600 ? 2 : 1);
        return GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: crossAxisCount,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          childAspectRatio: 2,
          children: [
            _buildStatCard('Total Claims', stats['totalClaims'].toString(), Icons.assignment, Colors.blue),
            _buildStatCard('Total Billing', format.format(stats['totalBills']), Icons.account_balance_wallet, Colors.purple),
            _buildStatCard('Total Paid', format.format(stats['totalAdvances'] + stats['totalSettlements']), Icons.payments, Colors.green),
            _buildStatCard('Pending Balance', format.format(stats['totalPending']), Icons.pending_actions, Colors.orange),
          ],
        );
      },
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 28),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(title, style: const TextStyle(color: Colors.grey, fontWeight: FontWeight.w500)),
                  FittedBox(
                    fit: Fit.scaleDown,
                    child: Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildClaimsTable(BuildContext context, List<Claim> claims, NumberFormat format) {
    if (claims.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(40.0),
          child: Column(
            children: [
              Icon(Icons.inbox, size: 64, color: Colors.grey),
              SizedBox(height: 16),
              Text('No claims found. Start by creating one.', style: TextStyle(color: Colors.grey)),
            ],
          ),
        ),
      );
    }

    return Card(
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          columnSpacing: 24,
          showCheckboxColumn: false,
          columns: const [
            DataColumn(label: Text('Claim ID')),
            DataColumn(label: Text('Patient')),
            DataColumn(label: Text('Insurance')),
            DataColumn(label: Text('Status')),
            DataColumn(label: Text('Total Amount')),
            DataColumn(label: Text('Pending')),
            DataColumn(label: Text('Date')),
          ],
          rows: claims.map((claim) {
            return DataRow(
              onSelectChanged: (_) => context.push('/details/${claim.id}'),
              cells: [
                DataCell(Text(claim.claimNumber, style: const TextStyle(fontWeight: FontWeight.bold))),
                DataCell(Text(claim.patientName)),
                DataCell(Text(claim.insuranceProvider)),
                DataCell(_buildStatusChip(claim.status)),
                DataCell(Text(format.format(claim.totalBillAmount))),
                DataCell(Text(
                  format.format(claim.pendingAmount),
                  style: TextStyle(
                    color: claim.pendingAmount > 0 ? Colors.red : Colors.green,
                    fontWeight: FontWeight.bold,
                  ),
                )),
                DataCell(Text(DateFormat('MMM dd, yyyy').format(claim.createdAt))),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildStatusChip(ClaimStatus status) {
    final color = AppTheme.getStatusColor(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.5)),
      ),
      child: Text(
        status.displayName,
        style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.bold),
      ),
    );
  }
}
