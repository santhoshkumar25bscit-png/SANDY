import 'package:material_ui/material_ui.dart';

import '../services/donation_service.dart';
import 'new_donation_screen.dart';

class FoodDonationManagementScreen extends StatefulWidget {
  const FoodDonationManagementScreen({super.key, this.donationService});

  final DonationService? donationService;

  @override
  State<FoodDonationManagementScreen> createState() => _FoodDonationManagementScreenState();
}

class _FoodDonationManagementScreenState extends State<FoodDonationManagementScreen> {
  static const _statusFilters = ['All', 'Scheduled', 'Picked Up', 'Delivered'];

  late final DonationService _donationService = widget.donationService ?? DonationService();
  final _searchController = TextEditingController();
  List<DonationRecord> _donations = const [];
  String _selectedStatus = 'All';
  String _searchQuery = '';
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadDonations();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadDonations() async {
    final items = await _donationService.getDonations();
    if (!mounted) return;
    setState(() {
      _donations = items;
      _isLoading = false;
    });
  }

  List<DonationRecord> get _filteredDonations {
    final query = _searchQuery.trim().toLowerCase();
    return _donations.where((d) {
      final matchesStatus = _selectedStatus == 'All' || d.status == _selectedStatus;
      final matchesQuery = query.isEmpty ||
          d.itemTitle.toLowerCase().contains(query) ||
          d.category.toLowerCase().contains(query) ||
          d.pickupAddress.toLowerCase().contains(query);
      return matchesStatus && matchesQuery;
    }).toList();
  }

  String _nextStatus(String current) {
    return switch (current) {
      'Scheduled' => 'Picked Up',
      'Picked Up' => 'Delivered',
      _ => 'Scheduled',
    };
  }

  Future<void> _advanceStatus(DonationRecord record) async {
    final next = _nextStatus(record.status);
    await _donationService.updateDonationStatus(record.id, next);
    await _loadDonations();
  }

  Future<void> _deleteDonation(DonationRecord record) async {
    await _donationService.deleteDonation(record.id);
    await _loadDonations();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Removed "${record.itemTitle}".')),
    );
  }

  Future<void> _openNewDonation() async {
    final created = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => NewDonationScreen(
          initialCategory: 'Fresh Produce & Meals',
          donationService: _donationService,
        ),
      ),
    );
    if (created == true) {
      await _loadDonations();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final textTheme = theme.textTheme;
    final items = _filteredDonations;

    final scheduledCount = _donations.where((d) => d.status == 'Scheduled').length;
    final pickedUpCount = _donations.where((d) => d.status == 'Picked Up').length;
    final deliveredCount = _donations.where((d) => d.status == 'Delivered').length;

    return Scaffold(
      appBar: AppBar(title: const Text('Food Donation Management')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openNewDonation,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add Donation'),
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
                        child: _StatCard(
                          label: 'Scheduled',
                          value: '$scheduledCount',
                          color: colors.primaryContainer,
                          textColor: colors.onPrimaryContainer,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _StatCard(
                          label: 'Picked Up',
                          value: '$pickedUpCount',
                          color: colors.secondaryContainer,
                          textColor: colors.onSecondaryContainer,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _StatCard(
                          label: 'Delivered',
                          value: '$deliveredCount',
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
                      hintText: 'Search food donations...',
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
                          Icon(Icons.volunteer_activism_outlined, size: 42, color: colors.primary),
                          const SizedBox(height: 12),
                          Text(
                            'No food donations yet',
                            style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Tap "Add Donation" to schedule a fresh food or supply donation.',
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
                                      record.itemTitle,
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
                                '${record.quantity} ${record.unit} • ${record.category}',
                                style: textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Pickup: ${record.pickupAddress}',
                                style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                              ),
                              if (record.notes.isNotEmpty) ...[
                                const SizedBox(height: 4),
                                Text(
                                  'Notes: ${record.notes}',
                                  style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                                ),
                              ],
                              const SizedBox(height: 12),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  TextButton.icon(
                                    onPressed: () => _deleteDonation(record),
                                    icon: const Icon(Icons.delete_outline, size: 18),
                                    label: const Text('Remove'),
                                  ),
                                  const SizedBox(width: 8),
                                  FilledButton.tonalIcon(
                                    onPressed: () => _advanceStatus(record),
                                    icon: const Icon(Icons.sync_rounded, size: 18),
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

class _StatCard extends StatelessWidget {
  const _StatCard({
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
