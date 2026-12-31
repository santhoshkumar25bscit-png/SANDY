import 'package:material_ui/material_ui.dart';

import '../services/donation_service.dart';
import '../services/medicine_donation_service.dart';

class AvailableDonationItem {
  const AvailableDonationItem({
    required this.id,
    required this.title,
    required this.type,
    required this.quantityLabel,
    required this.location,
    required this.status,
  });

  final String id;
  final String title;
  final String type;
  final String quantityLabel;
  final String location;
  final String status;
}

class AvailableDonationsScreen extends StatefulWidget {
  const AvailableDonationsScreen({
    super.key,
    this.initialQuery = '',
    this.donationService,
    this.medicineService,
  });

  final String initialQuery;
  final DonationService? donationService;
  final MedicineDonationService? medicineService;

  @override
  State<AvailableDonationsScreen> createState() => _AvailableDonationsScreenState();
}

class _AvailableDonationsScreenState extends State<AvailableDonationsScreen> {
  static const _filters = ['All', 'Food & Water', 'Medicine & Kits'];

  static const _hubDefaults = <AvailableDonationItem>[
    AvailableDonationItem(
      id: 'hub_food_1',
      title: 'Fresh Vegetable & Grain Packs',
      type: 'Food & Water',
      quantityLabel: '20 packs',
      location: 'Central FreshAid Hub',
      status: 'Available',
    ),
    AvailableDonationItem(
      id: 'hub_med_1',
      title: 'Sterile First Aid & Bandage Kits',
      type: 'Medicine & Kits',
      quantityLabel: '15 kits',
      location: 'North Relief Clinic',
      status: 'Available',
    ),
    AvailableDonationItem(
      id: 'hub_water_1',
      title: 'Sealed Drinking Water & ORS',
      type: 'Food & Water',
      quantityLabel: '40 bottles',
      location: 'East Community Center',
      status: 'Available',
    ),
  ];

  late final DonationService _donationService =
      widget.donationService ?? DonationService();
  late final MedicineDonationService _medicineService =
      widget.medicineService ?? MedicineDonationService();

  late final TextEditingController _searchController =
      TextEditingController(text: widget.initialQuery);
  List<AvailableDonationItem> _items = const [];
  final Set<String> _claimedIds = <String>{};
  String _selectedFilter = 'All';
  late String _searchQuery = widget.initialQuery;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadAvailable();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadAvailable() async {
    final foodDonations = await _donationService.getDonations();
    final medicineDonations = await _medicineService.getMedicines();

    final combined = <AvailableDonationItem>[
      ...foodDonations
          .where((d) => d.status != 'Delivered')
          .map(
            (d) => AvailableDonationItem(
              id: d.id,
              title: d.itemTitle,
              type: 'Food & Water',
              quantityLabel: '${d.quantity} ${d.unit}',
              location: d.pickupAddress,
              status: d.status,
            ),
          ),
      ...medicineDonations
          .where((m) => m.status != 'Dispatched')
          .map(
            (m) => AvailableDonationItem(
              id: m.id,
              title: m.medicineName,
              type: 'Medicine & Kits',
              quantityLabel: '${m.quantity} × ${m.dosageForm}',
              location: m.pickupAddress,
              status: m.status,
            ),
          ),
      ..._hubDefaults,
    ];

    if (!mounted) return;
    setState(() {
      _items = combined;
      _isLoading = false;
    });
  }

  List<AvailableDonationItem> get _filteredItems {
    return _items.where((item) {
      final matchesFilter = _selectedFilter == 'All' || item.type == _selectedFilter;
      final q = _searchQuery.trim().toLowerCase();
      final matchesQuery = q.isEmpty ||
          item.title.toLowerCase().contains(q) ||
          item.location.toLowerCase().contains(q);
      return matchesFilter && matchesQuery;
    }).toList();
  }

  void _claimItem(AvailableDonationItem item) {
    setState(() => _claimedIds.add(item.id));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Reserved "${item.title}" from ${item.location}.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final textTheme = theme.textTheme;
    final visible = _filteredItems;

    return Scaffold(
      appBar: AppBar(title: const Text('Available Donations')),
      body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                children: [
                  TextField(
                    controller: _searchController,
                    onChanged: (value) => setState(() => _searchQuery = value),
                    decoration: InputDecoration(
                      hintText: 'Search available items or hubs...',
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
                  ...visible.map((item) {
                    final isClaimed = _claimedIds.contains(item.id);
                    final isFood = item.type == 'Food & Water';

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
                                Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: isFood
                                        ? colors.primaryContainer
                                        : colors.secondaryContainer,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Icon(
                                    isFood ? Icons.eco_rounded : Icons.medication_rounded,
                                    color: isFood
                                        ? colors.onPrimaryContainer
                                        : colors.onSecondaryContainer,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item.title,
                                        style: textTheme.titleSmall?.copyWith(
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '${item.quantityLabel} • ${item.location}',
                                        style: textTheme.bodySmall?.copyWith(
                                          color: colors.onSurfaceVariant,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: colors.surfaceContainerHighest,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    isClaimed ? 'Reserved' : item.type,
                                    style: textTheme.labelSmall?.copyWith(fontWeight: FontWeight.w700),
                                  ),
                                ),
                                FilledButton.tonalIcon(
                                  onPressed: isClaimed ? null : () => _claimItem(item),
                                  icon: Icon(
                                    isClaimed ? Icons.check_rounded : Icons.volunteer_activism_rounded,
                                    size: 18,
                                  ),
                                  label: Text(isClaimed ? 'Reserved' : 'Request / Claim'),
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
