import 'package:material_ui/material_ui.dart';

import '../services/emergency_request_service.dart';

class EmergencyRequestScreen extends StatefulWidget {
  const EmergencyRequestScreen({super.key, this.requestService});

  final EmergencyRequestService? requestService;

  @override
  State<EmergencyRequestScreen> createState() => _EmergencyRequestScreenState();
}

class _EmergencyRequestScreenState extends State<EmergencyRequestScreen> {
  static const _filters = ['All', 'Critical', 'High', 'Open', 'Fulfilled'];
  static const _categories = [
    'First Aid Kits',
    'Fresh Food & Water',
    'Medicine & O2',
    'Shelter & Blankets',
  ];
  static const _urgencies = ['Critical', 'High'];

  late final EmergencyRequestService _service =
      widget.requestService ?? EmergencyRequestService();
  List<EmergencyRequestRecord> _requests = const [];
  String _selectedFilter = 'All';
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadRequests();
  }

  Future<void> _loadRequests() async {
    final items = await _service.getRequests();
    if (!mounted) return;
    setState(() {
      _requests = items;
      _isLoading = false;
    });
  }

  List<EmergencyRequestRecord> get _filteredRequests {
    if (_selectedFilter == 'All') return _requests;
    return _requests
        .where((r) => r.urgency == _selectedFilter || r.status == _selectedFilter)
        .toList();
  }

  Future<void> _markFulfilled(EmergencyRequestRecord record) async {
    await _service.markFulfilled(record.id);
    await _loadRequests();
  }

  Future<void> _deleteRequest(EmergencyRequestRecord record) async {
    await _service.deleteRequest(record.id);
    await _loadRequests();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Removed request "${record.title}".')),
    );
  }

  Future<void> _openCreateSheet() async {
    final formKey = GlobalKey<FormState>();
    final titleController = TextEditingController();
    final qtyController = TextEditingController();
    final locationController = TextEditingController();
    final phoneController = TextEditingController();
    final detailsController = TextEditingController();
    String selectedCategory = _categories.first;
    String selectedUrgency = _urgencies.first;

    final created = await showModalBottomSheet<bool>(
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
                        'Post Emergency Request',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: titleController,
                        decoration: const InputDecoration(
                          labelText: 'Urgent Need Title',
                          hintText: 'e.g., Trauma kits for flood shelter',
                          border: OutlineInputBorder(),
                        ),
                        validator: (v) =>
                            (v == null || v.trim().isEmpty) ? 'Enter a request title' : null,
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              initialValue: selectedCategory,
                              decoration: const InputDecoration(
                                labelText: 'Category',
                                border: OutlineInputBorder(),
                              ),
                              items: _categories
                                  .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                                  .toList(),
                              onChanged: (v) {
                                if (v != null) setSheetState(() => selectedCategory = v);
                              },
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              initialValue: selectedUrgency,
                              decoration: const InputDecoration(
                                labelText: 'Urgency',
                                border: OutlineInputBorder(),
                              ),
                              items: _urgencies
                                  .map((u) => DropdownMenuItem(value: u, child: Text(u)))
                                  .toList(),
                              onChanged: (v) {
                                if (v != null) setSheetState(() => selectedUrgency = v);
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: qtyController,
                        decoration: const InputDecoration(
                          labelText: 'Quantity Needed',
                          hintText: 'e.g., 25 kits / 50 meal packs',
                          border: OutlineInputBorder(),
                        ),
                        validator: (v) =>
                            (v == null || v.trim().isEmpty) ? 'Enter needed quantity' : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: locationController,
                        decoration: const InputDecoration(
                          labelText: 'Delivery Location',
                          border: OutlineInputBorder(),
                        ),
                        validator: (v) =>
                            (v == null || v.trim().isEmpty) ? 'Enter delivery location' : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: phoneController,
                        keyboardType: TextInputType.phone,
                        decoration: const InputDecoration(
                          labelText: 'Emergency Contact Phone',
                          border: OutlineInputBorder(),
                        ),
                        validator: (v) => (v == null || v.trim().length < 7)
                            ? 'Enter valid contact phone'
                            : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: detailsController,
                        maxLines: 2,
                        decoration: const InputDecoration(
                          labelText: 'Additional Details (Optional)',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 16),
                      FilledButton.icon(
                        onPressed: () async {
                          if (!formKey.currentState!.validate()) return;
                          await _service.addRequest(
                            EmergencyRequestRecord(
                              id: DateTime.now().millisecondsSinceEpoch.toString(),
                              title: titleController.text.trim(),
                              category: selectedCategory,
                              urgency: selectedUrgency,
                              neededQuantity: qtyController.text.trim(),
                              location: locationController.text.trim(),
                              contactPhone: phoneController.text.trim(),
                              details: detailsController.text.trim(),
                              status: 'Open',
                              createdAtIso: DateTime.now().toIso8601String(),
                            ),
                          );
                          if (!context.mounted) return;
                          Navigator.of(context).pop(true);
                        },
                        icon: const Icon(Icons.campaign_outlined),
                        label: const Text('Submit Emergency Request'),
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

    titleController.dispose();
    qtyController.dispose();
    locationController.dispose();
    phoneController.dispose();
    detailsController.dispose();

    if (created == true) {
      await _loadRequests();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final textTheme = theme.textTheme;
    final items = _filteredRequests;

    return Scaffold(
      appBar: AppBar(title: const Text('Emergency Requests')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openCreateSheet,
        icon: const Icon(Icons.sos_rounded),
        label: const Text('Post Request'),
      ),
      body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 88),
                children: [
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: colors.errorContainer,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.emergency_share_rounded, color: colors.onErrorContainer, size: 30),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Urgent Aid Dispatch',
                                style: textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  color: colors.onErrorContainer,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Request critical food, water, or medical supplies for immediate response.',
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
                  if (items.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: colors.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Column(
                        children: [
                          Icon(Icons.campaign_outlined, size: 42, color: colors.primary),
                          const SizedBox(height: 12),
                          Text(
                            'No emergency requests',
                            style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Tap "Post Request" to broadcast an urgent FreshAid supply need.',
                            textAlign: TextAlign.center,
                            style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                          ),
                        ],
                      ),
                    )
                  else
                    ...items.map((record) {
                      final isFulfilled = record.status == 'Fulfilled';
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
                                      record.title,
                                      style: textTheme.titleMedium?.copyWith(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: isFulfilled
                                          ? colors.primaryContainer
                                          : colors.errorContainer,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Text(
                                      isFulfilled ? 'Fulfilled' : record.urgency,
                                      style: textTheme.labelSmall?.copyWith(
                                        fontWeight: FontWeight.w700,
                                        color: isFulfilled
                                            ? colors.onPrimaryContainer
                                            : colors.onErrorContainer,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(
                                '${record.category} • Needed: ${record.neededQuantity}',
                                style: textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${record.location} • ${record.contactPhone}',
                                style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                              ),
                              const SizedBox(height: 12),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  TextButton.icon(
                                    onPressed: () => _deleteRequest(record),
                                    icon: const Icon(Icons.delete_outline, size: 18),
                                    label: const Text('Remove'),
                                  ),
                                  if (!isFulfilled) ...[
                                    const SizedBox(width: 8),
                                    FilledButton.tonalIcon(
                                      onPressed: () => _markFulfilled(record),
                                      icon: const Icon(Icons.check_circle_outline, size: 18),
                                      label: const Text('Mark Fulfilled'),
                                    ),
                                  ],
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
