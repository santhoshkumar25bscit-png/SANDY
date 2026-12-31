import 'package:material_ui/material_ui.dart';

import '../services/medicine_donation_service.dart';
import 'expired_donations_screen.dart';

enum ExpiryStatus { expired, expiringSoon, safe }

class ExpiryTrackerScreen extends StatefulWidget {
  const ExpiryTrackerScreen({super.key, this.medicineService});

  final MedicineDonationService? medicineService;

  @override
  State<ExpiryTrackerScreen> createState() => _ExpiryTrackerScreenState();
}

class _ExpiryTrackerScreenState extends State<ExpiryTrackerScreen> {
  static const _filters = ['All', 'Expired', 'Expiring Soon', 'Safe'];

  late final MedicineDonationService _service =
      widget.medicineService ?? MedicineDonationService();
  List<MedicineDonationRecord> _items = const [];
  String _selectedFilter = 'All';
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadItems();
  }

  Future<void> _loadItems() async {
    final items = await _service.getMedicines();
    if (!mounted) return;
    setState(() {
      _items = items;
      _isLoading = false;
    });
  }

  DateTime? _parseExpiry(String raw) {
    final trimmed = raw.trim();
    final slashMatch = RegExp(r'^(\d{1,2})/(\d{4})$').firstMatch(trimmed);
    if (slashMatch != null) {
      final month = int.tryParse(slashMatch.group(1)!);
      final year = int.tryParse(slashMatch.group(2)!);
      if (month != null && year != null && month >= 1 && month <= 12) {
        return DateTime(year, month + 1, 0);
      }
    }
    final isoMatch = RegExp(r'^(\d{4})-(\d{1,2})').firstMatch(trimmed);
    if (isoMatch != null) {
      final year = int.tryParse(isoMatch.group(1)!);
      final month = int.tryParse(isoMatch.group(2)!);
      if (month != null && year != null && month >= 1 && month <= 12) {
        return DateTime(year, month + 1, 0);
      }
    }
    return null;
  }

  ExpiryStatus _classifyExpiry(String raw) {
    final expiry = _parseExpiry(raw);
    if (expiry == null) return ExpiryStatus.safe;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    if (expiry.isBefore(today)) return ExpiryStatus.expired;
    final soonCutoff = today.add(const Duration(days: 90));
    if (!expiry.isAfter(soonCutoff)) return ExpiryStatus.expiringSoon;
    return ExpiryStatus.safe;
  }

  String _statusLabel(ExpiryStatus status) {
    return switch (status) {
      ExpiryStatus.expired => 'Expired',
      ExpiryStatus.expiringSoon => 'Expiring Soon',
      ExpiryStatus.safe => 'Safe',
    };
  }

  List<MedicineDonationRecord> get _filteredItems {
    if (_selectedFilter == 'All') return _items;
    return _items.where((item) => _statusLabel(_classifyExpiry(item.expiryDate)) == _selectedFilter).toList();
  }

  Future<void> _removeItem(MedicineDonationRecord record) async {
    await _service.deleteMedicine(record.id);
    await _loadItems();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Removed "${record.medicineName}" from tracker.')),
    );
  }

  Future<void> _openQuickAddDialog() async {
    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController();
    final expiryController = TextEditingController();
    final qtyController = TextEditingController(text: '1');

    final added = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Track New Item Expiry'),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: nameController,
                  decoration: const InputDecoration(
                    labelText: 'Item / Medicine Name',
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Enter item name' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: expiryController,
                  decoration: const InputDecoration(
                    labelText: 'Expiry Date (MM/YYYY)',
                    hintText: '06/2027',
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Enter expiry date' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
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
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () async {
                if (!formKey.currentState!.validate()) return;
                await _service.addMedicine(
                  MedicineDonationRecord(
                    id: DateTime.now().millisecondsSinceEpoch.toString(),
                    medicineName: nameController.text.trim(),
                    dosageForm: 'Pack',
                    quantity: int.tryParse(qtyController.text.trim()) ?? 1,
                    expiryDate: expiryController.text.trim(),
                    storageType: 'Room Temp',
                    pickupAddress: 'FreshAid Hub',
                    status: 'Pending Check',
                    createdAtIso: DateTime.now().toIso8601String(),
                  ),
                );
                if (!context.mounted) return;
                Navigator.of(context).pop(true);
              },
              child: const Text('Track Item'),
            ),
          ],
        );
      },
    );

    nameController.dispose();
    expiryController.dispose();
    qtyController.dispose();

    if (added == true) {
      await _loadItems();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final textTheme = theme.textTheme;

    final expiredCount =
        _items.where((i) => _classifyExpiry(i.expiryDate) == ExpiryStatus.expired).length;
    final soonCount =
        _items.where((i) => _classifyExpiry(i.expiryDate) == ExpiryStatus.expiringSoon).length;
    final safeCount =
        _items.where((i) => _classifyExpiry(i.expiryDate) == ExpiryStatus.safe).length;
    final visible = _filteredItems;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Donation Expiry Tracker'),
        actions: [
          TextButton.icon(
            onPressed: () async {
              await Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => ExpiredDonationsScreen(medicineService: _service),
                ),
              );
              await _loadItems();
            },
            icon: const Icon(Icons.report_problem_outlined, size: 18),
            label: const Text('Expired'),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openQuickAddDialog,
        icon: const Icon(Icons.event_available_rounded),
        label: const Text('Track Item'),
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
                        child: _ExpiryStatBox(
                          label: 'Expired',
                          count: '$expiredCount',
                          color: colors.errorContainer,
                          textColor: colors.onErrorContainer,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _ExpiryStatBox(
                          label: 'Soon',
                          count: '$soonCount',
                          color: colors.tertiaryContainer,
                          textColor: colors.onTertiaryContainer,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _ExpiryStatBox(
                          label: 'Safe',
                          count: '$safeCount',
                          color: colors.primaryContainer,
                          textColor: colors.onPrimaryContainer,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 40,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: _filters.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 8),
                      itemBuilder: (context, index) {
                        final filter = _filters[index];
                        return FilterChip(
                          label: Text(filter),
                          selected: _selectedFilter == filter,
                          onSelected: (_) => setState(() => _selectedFilter = filter),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (visible.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: colors.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Column(
                        children: [
                          Icon(Icons.event_note_outlined, size: 42, color: colors.primary),
                          const SizedBox(height: 12),
                          Text(
                            'No expiry records found',
                            style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Tap "Track Item" or add medicines to monitor upcoming expiration dates.',
                            textAlign: TextAlign.center,
                            style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                          ),
                        ],
                      ),
                    )
                  else
                    ...visible.map((record) {
                      final expiryStatus = _classifyExpiry(record.expiryDate);
                      final badgeColor = switch (expiryStatus) {
                        ExpiryStatus.expired => colors.errorContainer,
                        ExpiryStatus.expiringSoon => colors.tertiaryContainer,
                        ExpiryStatus.safe => colors.primaryContainer,
                      };
                      final badgeTextColor = switch (expiryStatus) {
                        ExpiryStatus.expired => colors.onErrorContainer,
                        ExpiryStatus.expiringSoon => colors.onTertiaryContainer,
                        ExpiryStatus.safe => colors.onPrimaryContainer,
                      };

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: colors.surfaceContainerLow,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: colors.outlineVariant.withValues(alpha: 0.5)),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      record.medicineName,
                                      style: textTheme.titleSmall?.copyWith(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Expires: ${record.expiryDate} • Qty: ${record.quantity}',
                                      style: textTheme.bodySmall?.copyWith(
                                        color: colors.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: badgeColor,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  _statusLabel(expiryStatus),
                                  style: textTheme.labelSmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: badgeTextColor,
                                  ),
                                ),
                              ),
                              IconButton(
                                onPressed: () => _removeItem(record),
                                icon: const Icon(Icons.delete_outline, size: 20),
                                tooltip: 'Remove',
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

class _ExpiryStatBox extends StatelessWidget {
  const _ExpiryStatBox({
    required this.label,
    required this.count,
    required this.color,
    required this.textColor,
  });

  final String label;
  final String count;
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
            count,
            style: textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
              color: textColor,
            ),
          ),
          const SizedBox(height: 2),
          Text(label, style: textTheme.labelMedium?.copyWith(color: textColor)),
        ],
      ),
    );
  }
}
