import 'package:material_ui/material_ui.dart';

import '../services/medicine_donation_service.dart';

class ExpiredDonationsScreen extends StatefulWidget {
  const ExpiredDonationsScreen({super.key, this.medicineService});

  final MedicineDonationService? medicineService;

  @override
  State<ExpiredDonationsScreen> createState() => _ExpiredDonationsScreenState();
}

class _ExpiredDonationsScreenState extends State<ExpiredDonationsScreen> {
  late final MedicineDonationService _service =
      widget.medicineService ?? MedicineDonationService();
  List<MedicineDonationRecord> _expiredItems = const [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadExpired();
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

  bool _isExpired(String raw) {
    final expiry = _parseExpiry(raw);
    if (expiry == null) return false;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return expiry.isBefore(today);
  }

  Future<void> _loadExpired() async {
    final all = await _service.getMedicines();
    if (!mounted) return;
    setState(() {
      _expiredItems = all.where((item) => _isExpired(item.expiryDate)).toList();
      _isLoading = false;
    });
  }

  Future<void> _disposeItem(MedicineDonationRecord record) async {
    await _service.deleteMedicine(record.id);
    await _loadExpired();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Removed expired item "${record.medicineName}".')),
    );
  }

  Future<void> _clearAllExpired() async {
    for (final item in _expiredItems) {
      await _service.deleteMedicine(item.id);
    }
    await _loadExpired();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('All expired donations cleared.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final textTheme = theme.textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Expired Donations'),
        actions: [
          if (_expiredItems.isNotEmpty)
            TextButton(
              onPressed: _clearAllExpired,
              child: const Text('Clear All'),
            ),
        ],
      ),
      body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: colors.errorContainer,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.report_problem_outlined, color: colors.onErrorContainer),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Quarantine & Safe Disposal',
                                style: textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  color: colors.onErrorContainer,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${_expiredItems.length} expired batch(es) separated from active FreshAid stock.',
                                style: textTheme.bodySmall?.copyWith(
                                  color: colors.onErrorContainer,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  if (_expiredItems.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: colors.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Column(
                        children: [
                          Icon(Icons.verified_outlined, size: 44, color: colors.primary),
                          const SizedBox(height: 12),
                          Text(
                            'No Expired Donations',
                            style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'All tracked donations are currently within their valid shelf life.',
                            textAlign: TextAlign.center,
                            style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                          ),
                        ],
                      ),
                    )
                  else
                    ..._expiredItems.map((record) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: colors.surfaceContainerLow,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: colors.error.withValues(alpha: 0.35)),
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
                                      'Expired: ${record.expiryDate} • Qty: ${record.quantity} (${record.dosageForm})',
                                      style: textTheme.bodySmall?.copyWith(color: colors.error),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      'Location: ${record.pickupAddress}',
                                      style: textTheme.bodySmall?.copyWith(
                                        color: colors.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              FilledButton.tonalIcon(
                                onPressed: () => _disposeItem(record),
                                icon: const Icon(Icons.delete_outline, size: 18),
                                label: const Text('Remove'),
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
