import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/claims_provider.dart';
import '../../domain/models/claim_model.dart';

class ClaimFormScreen extends ConsumerStatefulWidget {
  final String? claimId;
  const ClaimFormScreen({super.key, this.claimId});

  @override
  ConsumerState<ClaimFormScreen> createState() => _ClaimFormScreenState();
}

class _ClaimFormScreenState extends ConsumerState<ClaimFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _patientIdController;
  late TextEditingController _providerController;
  late TextEditingController _claimNumController;
  late TextEditingController _advancesController;
  late ClaimStatus _selectedStatus;

  @override
  void initState() {
    super.initState();
    final claim = widget.claimId != null 
        ? ref.read(claimServiceProvider).getClaimById(widget.claimId!) 
        : null;

    _nameController = TextEditingController(text: claim?.patientName ?? '');
    _patientIdController = TextEditingController(text: claim?.patientId ?? '');
    _providerController = TextEditingController(text: claim?.insuranceProvider ?? '');
    _claimNumController = TextEditingController(text: claim?.claimNumber ?? '');
    _advancesController = TextEditingController(text: claim?.advances.toString() ?? '0.0');
    _selectedStatus = claim?.status ?? ClaimStatus.draft;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _patientIdController.dispose();
    _providerController.dispose();
    _claimNumController.dispose();
    _advancesController.dispose();
    super.dispose();
  }

  void _saveForm() {
    if (_formKey.currentState!.validate()) {
      final service = ref.read(claimServiceProvider);
      
      if (widget.claimId == null) {
        final newClaim = service.createClaim(
          patientName: _nameController.text,
          patientId: _patientIdController.text,
          insuranceProvider: _providerController.text,
          claimNumber: _claimNumController.text,
        ).copyWith(
          advances: double.tryParse(_advancesController.text) ?? 0.0,
          status: _selectedStatus,
        );
        ref.read(claimsProvider.notifier).updateClaim(newClaim);
      } else {
        final existing = service.getClaimById(widget.claimId!)!;
        final updated = existing.copyWith(
          patientName: _nameController.text,
          patientId: _patientIdController.text,
          insuranceProvider: _providerController.text,
          claimNumber: _claimNumController.text,
          advances: double.tryParse(_advancesController.text) ?? 0.0,
          status: _selectedStatus,
          updatedAt: DateTime.now(),
        );
        ref.read(claimsProvider.notifier).updateClaim(updated);
      }
      
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.claimId != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Claim' : 'Create New Claim'),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(32.0),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                   Card(
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Patient Information', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 24),
                          Row(
                            children: [
                              Expanded(
                                child: TextFormField(
                                  controller: _nameController,
                                  decoration: const InputDecoration(labelText: 'Patient Name', prefixIcon: Icon(Icons.person)),
                                  validator: (v) => v!.isEmpty ? 'Required' : null,
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: TextFormField(
                                  controller: _patientIdController,
                                  decoration: const InputDecoration(labelText: 'Patient ID', prefixIcon: Icon(Icons.badge)),
                                  validator: (v) => v!.isEmpty ? 'Required' : null,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _providerController,
                            decoration: const InputDecoration(labelText: 'Insurance Provider', prefixIcon: Icon(Icons.business)),
                            validator: (v) => v!.isEmpty ? 'Required' : null,
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(
                                child: TextFormField(
                                  controller: _claimNumController,
                                  decoration: const InputDecoration(labelText: 'Claim Number', prefixIcon: Icon(Icons.numbers)),
                                  validator: (v) => v!.isEmpty ? 'Required' : null,
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: TextFormField(
                                  controller: _advancesController,
                                  decoration: const InputDecoration(labelText: 'Initial Advances', prefixIcon: Icon(Icons.money)),
                                  keyboardType: TextInputType.number,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),
                          const Text('Claim Status', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 8),
                          DropdownButtonFormField<ClaimStatus>(
                            value: _selectedStatus,
                            decoration: const InputDecoration(prefixIcon: Icon(Icons.flag)),
                            items: ClaimStatus.values.map((status) {
                              return DropdownMenuItem(
                                value: status,
                                child: Text(status.displayName),
                              );
                            }).toList(),
                            onChanged: (v) => setState(() => _selectedStatus = v!),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: () => context.pop(),
                        child: const Text('Cancel'),
                      ),
                      const SizedBox(width: 16),
                      ElevatedButton(
                        onPressed: _saveForm,
                        child: Text(isEditing ? 'Update Claim' : 'Create Claim'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
