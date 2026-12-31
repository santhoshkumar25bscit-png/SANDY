import 'package:material_ui/material_ui.dart';

import 'new_donation_screen.dart';

class DonationCategory {
  const DonationCategory({
    required this.id,
    required this.title,
    required this.group,
    required this.description,
    required this.acceptedItems,
    required this.urgency,
    required this.icon,
  });

  final String id;
  final String title;
  final String group;
  final String description;
  final List<String> acceptedItems;
  final String urgency;
  final IconData icon;
}

class DonationCategoriesScreen extends StatefulWidget {
  const DonationCategoriesScreen({super.key});

  @override
  State<DonationCategoriesScreen> createState() => _DonationCategoriesScreenState();
}

class _DonationCategoriesScreenState extends State<DonationCategoriesScreen> {
  static const _filters = ['All', 'Urgent', 'Food', 'Medical', 'Supplies', 'Shelter'];

  static const _categories = <DonationCategory>[
    DonationCategory(
      id: 'fresh_food',
      title: 'Fresh Produce & Meals',
      group: 'Food',
      description: 'Nutritious produce, grains, and sealed meal packs for local families.',
      acceptedItems: ['Fresh fruits & vegetables', 'Rice & lentils', 'Ready-to-eat meal packs'],
      urgency: 'Urgent',
      icon: Icons.eco_rounded,
    ),
    DonationCategory(
      id: 'medical_kits',
      title: 'First Aid & Medical Kits',
      group: 'Medical',
      description: 'Essential wound care, antiseptics, and basic medical supplies.',
      acceptedItems: ['Sterile bandages & gauze', 'Antiseptic wipes', 'Digital thermometers'],
      urgency: 'Urgent',
      icon: Icons.medical_services_rounded,
    ),
    DonationCategory(
      id: 'clean_water',
      title: 'Clean Water & Hydration',
      group: 'Food',
      description: 'Safe drinking water and oral rehydration support for relief zones.',
      acceptedItems: ['Sealed water bottles', 'ORS hydration packets', 'Water purification tablets'],
      urgency: 'High Need',
      icon: Icons.water_drop_rounded,
    ),
    DonationCategory(
      id: 'hygiene_kits',
      title: 'Hygiene & Sanitation',
      group: 'Supplies',
      description: 'Daily hygiene essentials to prevent illness and keep communities safe.',
      acceptedItems: ['Antibacterial soap', 'Hand sanitizer', 'Toothbrushes & sanitary kits'],
      urgency: 'Standard',
      icon: Icons.clean_hands_rounded,
    ),
    DonationCategory(
      id: 'baby_care',
      title: 'Baby & Maternal Care',
      group: 'Medical',
      description: 'Dedicated care items for infants, toddlers, and expecting mothers.',
      acceptedItems: ['Infant formula', 'Diapers & wipes', 'Prenatal supplements'],
      urgency: 'High Need',
      icon: Icons.child_care_rounded,
    ),
    DonationCategory(
      id: 'warm_shelter',
      title: 'Warm Clothing & Blankets',
      group: 'Shelter',
      description: 'Clean blankets and weather-appropriate clothing for displaced families.',
      acceptedItems: ['Thermal blankets', 'Clean jackets & sweaters', 'Sleeping mats'],
      urgency: 'Standard',
      icon: Icons.bedtime_rounded,
    ),
  ];

  String _selectedFilter = 'All';
  String _searchQuery = '';
  final Set<String> _pledgedIds = <String>{};

  List<DonationCategory> get _filteredCategories {
    return _categories.where((category) {
      final matchesFilter = _selectedFilter == 'All' ||
          category.group == _selectedFilter ||
          category.urgency == _selectedFilter;
      final query = _searchQuery.trim().toLowerCase();
      final matchesQuery = query.isEmpty ||
          category.title.toLowerCase().contains(query) ||
          category.description.toLowerCase().contains(query);
      return matchesFilter && matchesQuery;
    }).toList();
  }

  void _openCategoryDetails(DonationCategory category) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final isPledged = _pledgedIds.contains(category.id);

    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(24, 4, 24, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: colors.primaryContainer,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(category.icon, color: colors.onPrimaryContainer, size: 26),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          category.title,
                          style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                        ),
                        Text(
                          '${category.group} • ${category.urgency}',
                          style: textTheme.bodySmall?.copyWith(color: colors.primary),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(category.description, style: textTheme.bodyMedium),
              const SizedBox(height: 16),
              Text(
                'Accepted Items',
                style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              ...category.acceptedItems.map(
                (item) => Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    children: [
                      Icon(Icons.check_circle_outline, size: 18, color: colors.primary),
                      const SizedBox(width: 8),
                      Expanded(child: Text(item)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 18),
              FilledButton.icon(
                onPressed: () async {
                  Navigator.of(context).pop();
                  final created = await Navigator.of(this.context).push<bool>(
                    MaterialPageRoute<bool>(
                      builder: (_) => NewDonationScreen(initialCategory: category.title),
                    ),
                  );
                  if (created == true && mounted) {
                    setState(() => _pledgedIds.add(category.id));
                  }
                },
                icon: Icon(isPledged ? Icons.check_rounded : Icons.volunteer_activism_rounded),
                label: Text(isPledged ? 'Donate Again' : 'Donate to This Category'),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final textTheme = theme.textTheme;
    final items = _filteredCategories;

    return Scaffold(
      appBar: AppBar(title: const Text('Donation Categories')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute<bool>(builder: (_) => const NewDonationScreen()),
          );
        },
        icon: const Icon(Icons.add_rounded),
        label: const Text('New Donation'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [colors.primary, colors.tertiary]),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'COMMUNITY RELIEF DRIVE',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.2,
                    ),
                  ),
                  SizedBox(height: 6),
                  Text(
                    'Choose a FreshAid donation category',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Select a category below to view needed items and pledge support.',
                    style: TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              onChanged: (value) => setState(() => _searchQuery = value),
              decoration: InputDecoration(
                hintText: 'Search categories or supplies...',
                prefixIcon: const Icon(Icons.search),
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
            if (items.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 32),
                child: Center(
                  child: Text(
                    'No donation categories match your filter.',
                    style: textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
                  ),
                ),
              )
            else
              ...items.map((category) {
                final isPledged = _pledgedIds.contains(category.id);
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Material(
                    color: colors.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(18),
                    child: InkWell(
                      onTap: () => _openCategoryDetails(category),
                      borderRadius: BorderRadius.circular(18),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: colors.primaryContainer,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Icon(
                                category.icon,
                                color: colors.onPrimaryContainer,
                                size: 24,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          category.title,
                                          style: textTheme.titleSmall?.copyWith(
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 3,
                                        ),
                                        decoration: BoxDecoration(
                                          color: category.urgency == 'Urgent'
                                              ? colors.errorContainer
                                              : colors.secondaryContainer,
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        child: Text(
                                          isPledged ? 'Pledged' : category.urgency,
                                          style: textTheme.labelSmall?.copyWith(
                                            fontWeight: FontWeight.w700,
                                            color: category.urgency == 'Urgent'
                                                ? colors.onErrorContainer
                                                : colors.onSecondaryContainer,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    category.description,
                                    style: textTheme.bodySmall?.copyWith(
                                      color: colors.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 6),
                            Icon(Icons.chevron_right_rounded, color: colors.onSurfaceVariant),
                          ],
                        ),
                      ),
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
