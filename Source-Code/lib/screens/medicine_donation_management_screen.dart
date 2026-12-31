import 'package:material_ui/material_ui.dart';

import '../services/medicine_donation_service.dart';

class MedicineDonationManagementScreen extends StatefulWidget {
  const MedicineDonationManagementScreen({super.key, this.medicineService});

  final MedicineDonationService? medicineService;

  @override
  State<MedicineDonationManagementScreen> createState() =>
      _MedicineDonationManagementScreenState();
}

class _MedicineDonationManagementScreenState extends State<MedicineDonationManagementScreen> {
  static const _statusFilters = ['All', 'Pending Check', 'Verified', 'Dispatched'];
  static const _dosageForms = ['Tablets', 'Syrup', 'First Aid Kit', 'Inhaler', 'Drops'];
  static const _storageTypes = ['Room Temp', 'Cool & Dry', 'Refrigerated'];

  late final MedicineDonationService _service =
      widget.medicineService ?? MedicineDonationService();
  final _searchController = TextEditingController();
  List<MedicineDonationRecord> _medicines = const [];
  String _selectedStatus = 'All';
  String _searchQuery = '';
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadMedicines();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadMedicines() async {
    final items = await _service.getMedicines();
    if (!mounted) return;
    setState(() {
      _medicines = items;
      _isLoading = false;
    });
  }

  List<MedicineDonationRecord> get _filteredMedicines {
    final query = _searchQuery.trim().toLowerCase();
    return _medicines.where((m) {
      final matchesStatus = _selectedStatus == 'All' || m.status == _selectedStatus;
      final matchesQuery = query.isEmpty ||
          m.medicineName.toLowerCase().contains(query) ||
          m.dosageForm.toLowerCase().contains(query) ||
          m.pickupAddress.toLowerCase().contains(query);
      return matchesStatus && matchesQuery;
    }).toList();
  }

  String _nextStatus(String current) {
    return switch (current) {
      'Pending Check' => 'Verified',
      'Verified' => 'Dispatched',
      _ => 'Pending Check',
    };
  }

  Future<void> _advanceStatus(MedicineDonationRecord record) async {
    await _service.updateStatus(record.id, _nextStatus(record.status));
    await _loadMedicines();
  }

  Future<void> _deleteMedicine(MedicineDonationRecord record) async {
    await _service.deleteMedicine(record.id);
    await _loadMedicines();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Removed "${record.medicineName}".')),
    );
  }

  Future<void> _openAddMedicineSheet() async {
    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController();
    final qtyController = TextEditingController(text: '1');
    final expiryController = TextEditingController();
    final addressController = TextEditingController();
    String selectedForm = _dosageForms.first;
    String selectedStorage = _storageTypes.first;

    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                4,
                20,
                MediaQuery.of(context).viewInsets.bottom + 24,
              ),
              child: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Add Medicine Donation',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: nameController,
                        decoration: const InputDecoration(
                          labelText: 'Medicine / Kit Name',
                          border: OutlineInputBorder(),
                        ),
                        validator: (v) =>
                            (v == null || v.trim().isEmpty) ? 'Enter medicine name' : null,
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              initialValue: selectedForm,
                              decoration: const InputDecoration(
                                labelText: 'Form',
                                border: OutlineInputBorder(),
                              ),
                              items: _dosageForms
                                  .map((f) => DropdownMenuItem(value: f, child: Text(f)))
                                  .toList(),
                              onChanged: (v) {
                                if (v != null) setSheetState(() => selectedForm = v);
                              },
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TextFormField(
                              controller: qtyController,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                labelText: 'Quantity',
                                border: OutlineInputBorder(),
                              ),
                              validator: (v) {
                                final n = int.tryParse(v?.trim() ?? '');
                                return (n == null || n <= 0) ? 'Invalid qty' : null;
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: expiryController,
                              decoration: const InputDecoration(
                                labelText: 'Expiry (MM/YYYY)',
                                hintText: '08/2027',
                                border: OutlineInputBorder(),
                              ),
                              validator: (v) =>
                                  (v == null || v.trim().isEmpty) ? 'Enter expiry' : null,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              initialValue: selectedStorage,
                              decoration: const InputDecoration(
                                labelText: 'Storage',
                                border: OutlineInputBorder(),
                              ),
                              items: _storageTypes
                                  .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                                  .toList(),
                              onChanged: (v) {
                                if (v != null) setSheetState(() => selectedStorage = v);
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: addressController,
                        decoration: const InputDecoration(
                          labelText: 'Pickup / Drop-off Location',
                          border: OutlineInputBorder(),
                        ),
                        validator: (v) =>
                            (v == null || v.trim().isEmpty) ? 'Enter location' : null,
                      ),
                      const SizedBox(height: 16),
                      FilledButton.icon(
                        onPressed: () async {
                          if (!formKey.currentState!.validate()) return;
                          final record = MedicineDonationRecord(
                            id: DateTime.now().millisecondsSinceEpoch.toString(),
                            medicineName: nameController.text.trim(),
                            dosageForm: selectedForm,
                            quantity: int.tryParse(qtyController.text.trim()) ?? 1,
                            expiryDate: expiryController.text.trim(),
                            storageType: selectedStorage,
                            pickupAddress: addressController.text.trim(),
                            status: 'Pending Check',
                            createdAtIso: DateTime.now().toIso8601String(),
                          );
                          await _service.addMedicine(record);
                          if (!context.mounted) return;
                          Navigator.of(context).pop(true);
                        },
                        icon: const Icon(Icons.medication_outlined),
                        label: const Text('Save Medicine Donation'),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );

    nameController.dispose();
    qtyController.dispose();
    expiryController.dispose();
    addressController.dispose();

    if (saved == true) {
      await _loadMedicines();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final textTheme = theme.textTheme;
    final items = _filteredMedicines;

    final pendingCount = _medicines.where((m) => m.status == 'Pending Check').length;
    final verifiedCount = _medicines.where((m) => m.status == 'Verified').length;
    final dispatchedCount = _medicines.where((m) => m.status == 'Dispatched').length;

    return Scaffold(
      appBar: AppBar(title: const Text('Medicine Donation Management')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddMedicineSheet,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add Medicine'),
      ),
      body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 88),
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: _MedicineStatCard(
                          label: 'Pending',
                          value: '$pendingCount',
                          color: colors.primaryContainer,
                          textColor: colors.onPrimaryContainer,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _MedicineStatCard(
                          label: 'Verified',
                          value: '$verifiedCount',
                          color: colors.secondaryContainer,
                          textColor: colors.onSecondaryContainer,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _MedicineStatCard(
                          label: 'Dispatched',
                          value: '$dispatchedCount',
                          color: colors.tertiaryContainer,
                          textColor: colors.onTertiaryContainer,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _searchController,
                    onChanged: (value) => setState(() => _searchQuery = value),
                    decoration: InputDecoration(
                      hintText: 'Search medicines by name or location...',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _searchQuery.isNotEmpty
                          ? IconButton(
                              onPressed: () {
                                _searchController.clear();
                                setState(() => _searchQuery = '');
                              },
                              icon: const Icon(Icons.clear),
                            )
                          : null,
                      filled: true,
                      fillColor: colors.surfaceContainerLow,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 40,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: _statusFilters.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 8),
                      itemBuilder: (context, index) {
                        final status = _statusFilters[index];
                        return FilterChip(
                          label: Text(status),
                          selected: _selectedStatus == status,
                          onSelected: (_) => setState(() => _selectedStatus = status),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (items.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: colors.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Column(
                        children: [
                          Icon(Icons.medication_liquid_outlined, size: 42, color: colors.primary),
                          const SizedBox(height: 12),
                          Text(
                            'No medicine donations yet',
                            style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Tap "Add Medicine" to log sealed medicines or first aid supplies with expiry tracking.',
                            textAlign: TextAlign.center,
                            style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                          ),
                        ],
                      ),
                    )
                  else
                    ...items.map((record) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: colors.surfaceContainerLow,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: colors.outlineVariant.withValues(alpha: 0.5)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      record.medicineName,
                                      style: textTheme.titleMedium?.copyWith(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: colors.primaryContainer,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Text(
                                      record.status,
                                      style: textTheme.labelSmall?.copyWith(
                                        fontWeight: FontWeight.w700,
                                        color: colors.onPrimaryContainer,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(
                                '${record.quantity} × ${record.dosageForm} • Exp: ${record.expiryDate}',
                                style: textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Storage: ${record.storageType} • ${record.pickupAddress}',
                                style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                              ),
                              const SizedBox(height: 12),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  TextButton.icon(
                                    onPressed: () => _deleteMedicine(record),
                                    icon: const Icon(Icons.delete_outline, size: 18),
                                    label: const Text('Remove'),
                                  ),
                                  const SizedBox(width: 8),
                                  FilledButton.tonalIcon(
                                    onPressed: () => _advanceStatus(record),
                                    icon: const Icon(Icons.verified_outlined, size: 18),
                                    label: Text('Mark ${_nextStatus(record.status)}'),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                ],
              ),
      ),
    );
  }
}

class _MedicineStatCard extends StatelessWidget {
  const _MedicineStatCard({
    required this.label,
    required this.value,
    required this.color,
    required this.textColor,
  });

  final String label;
  final String value;
  final Color color;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
              color: textColor,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: textTheme.labelMedium?.copyWith(color: textColor),
          ),
        ],
      ),
    );
  }
}
