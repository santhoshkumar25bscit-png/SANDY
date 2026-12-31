import 'package:material_ui/material_ui.dart';

import '../services/auth_service.dart';
import '../services/expiry_notification_service.dart';
import 'available_donations_screen.dart';
import 'donation_categories_screen.dart';
import 'emergency_request_screen.dart';
import 'expiry_tracker_screen.dart';
import 'food_donation_management_screen.dart';
import 'medicine_donation_management_screen.dart';
import 'notifications_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({
    super.key,
    required this.onCalculate,
    this.onOpenGuide,
    this.onOpenHistory,
    this.onOpenProfile,
    this.authService,
  });

  final VoidCallback onCalculate;
  final VoidCallback? onOpenGuide;
  final VoidCallback? onOpenHistory;
  final VoidCallback? onOpenProfile;
  final AuthService? authService;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late final AuthService _authService = widget.authService ?? AuthService();
  final ExpiryNotificationService _notificationService = ExpiryNotificationService();
  final _dashboardSearchController = TextEditingController();
  UserProfile _profile = const UserProfile();
  int _alertCount = 0;

  @override
  void dispose() {
    _dashboardSearchController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _loadProfile();
    _loadAlertCount();
  }

  Future<void> _loadProfile() async {
    final profile = await _authService.getUserProfile();
    if (!mounted) return;
    setState(() => _profile = profile);
  }

  Future<void> _loadAlertCount() async {
    final alerts = await _notificationService.getActiveAlerts();
    if (!mounted) return;
    setState(() => _alertCount = alerts.length);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final textTheme = theme.textTheme;
    final displayName = (_profile.name != null && _profile.name!.trim().isNotEmpty)
        ? _profile.name!.trim()
        : 'FreshAid Member';
    final hasEmergencyContact =
        _profile.emergencyContact != null && _profile.emergencyContact!.trim().isNotEmpty;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'FreshAid',
                      style: textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Welcome, $displayName',
                      style: textTheme.titleSmall?.copyWith(color: colors.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton.filledTonal(
                    onPressed: () async {
                      await Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const NotificationsScreen(),
                        ),
                      );
                      await _loadAlertCount();
                    },
                    tooltip: 'Expiry Alerts',
                    icon: Badge.count(
                      count: _alertCount,
                      isLabelVisible: _alertCount > 0,
                      child: Icon(
                        _alertCount > 0
                            ? Icons.notifications_active_outlined
                            : Icons.notifications_outlined,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filledTonal(
                    onPressed: widget.onOpenProfile,
                    icon: const Icon(Icons.person_outline_rounded),
                    tooltip: 'Open Profile',
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _dashboardSearchController,
            textInputAction: TextInputAction.search,
            onSubmitted: (query) {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => AvailableDonationsScreen(initialQuery: query.trim()),
                ),
              );
            },
            decoration: InputDecoration(
              hintText: 'Search donations, supplies, or hubs...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: IconButton(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => AvailableDonationsScreen(
                        initialQuery: _dashboardSearchController.text.trim(),
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.arrow_forward_rounded),
                tooltip: 'Search Donations',
              ),
              filled: true,
              fillColor: colors.surfaceContainerLow,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [colors.primary, colors.tertiary],
              ),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'EMERGENCY READY',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Quick First Aid & Care Hub',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Access step-by-step care instructions, calculators, and emergency details in one place.',
                  style: TextStyle(color: Colors.white70, height: 1.35),
                ),
                const SizedBox(height: 18),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    FilledButton.icon(
                      onPressed: widget.onOpenGuide ?? widget.onCalculate,
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: colors.primary,
                      ),
                      icon: const Icon(Icons.menu_book_rounded),
                      label: const Text('First Aid Guide'),
                    ),
                    OutlinedButton.icon(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const DonationCategoriesScreen(),
                          ),
                        );
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: const BorderSide(color: Colors.white54),
                      ),
                      icon: const Icon(Icons.volunteer_activism_outlined),
                      label: const Text('Donate Aid'),
                    ),
                    OutlinedButton.icon(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const EmergencyRequestScreen(),
                          ),
                        );
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: const BorderSide(color: Colors.white54),
                      ),
                      icon: const Icon(Icons.sos_rounded),
                      label: const Text('Emergency Request'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Quick Actions',
            style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.35,
            children: [
              _QuickActionCard(
                icon: Icons.medical_services_rounded,
                title: 'Available Aid',
                subtitle: 'Browse & claim',
                color: colors.primaryContainer,
                iconColor: colors.onPrimaryContainer,
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const AvailableDonationsScreen(),
                    ),
                  );
                },
              ),
              _QuickActionCard(
                icon: Icons.medication_rounded,
                title: 'Medicine Aid',
                subtitle: 'Verify & track',
                color: colors.secondaryContainer,
                iconColor: colors.onSecondaryContainer,
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const MedicineDonationManagementScreen(),
                    ),
                  );
                },
              ),
              _QuickActionCard(
                icon: Icons.inventory_rounded,
                title: 'Food Donations',
                subtitle: 'Manage & track',
                color: colors.tertiaryContainer,
                iconColor: colors.onTertiaryContainer,
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const FoodDonationManagementScreen(),
                    ),
                  );
                },
              ),
              _QuickActionCard(
                icon: Icons.contact_emergency_rounded,
                title: 'ICE Profile',
                subtitle: 'Medical & contacts',
                color: colors.surfaceContainerHighest,
                iconColor: colors.onSurface,
                onTap: widget.onOpenProfile ?? widget.onCalculate,
              ),
            ],
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: colors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: colors.outlineVariant.withValues(alpha: 0.5)),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: hasEmergencyContact ? colors.primaryContainer : colors.errorContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    hasEmergencyContact ? Icons.verified_user_rounded : Icons.warning_amber_rounded,
                    color: hasEmergencyContact ? colors.onPrimaryContainer : colors.onErrorContainer,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Emergency Readiness',
                        style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        hasEmergencyContact
                            ? 'Blood group: ${_profile.bloodGroup ?? 'Set'} • ICE contact ready'
                            : 'Add your blood group & emergency contact in Profile.',
                        style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
                if (widget.onOpenProfile != null)
                  TextButton(
                    onPressed: widget.onOpenProfile,
                    child: Text(hasEmergencyContact ? 'View' : 'Set Up'),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: colors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: colors.outlineVariant.withValues(alpha: 0.5)),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: colors.tertiaryContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.event_available_rounded,
                    color: colors.onTertiaryContainer,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Donation Expiry Tracker',
                        style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        'Monitor expired and soon-to-expire medicine & aid stock.',
                        style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
                TextButton(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const ExpiryTrackerScreen(),
                      ),
                    );
                  },
                  child: const Text('Open'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Common Care Topics',
            style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ActionChip(
                avatar: const Icon(Icons.healing_outlined, size: 18),
                label: const Text('Cuts & Burns'),
                onPressed: widget.onOpenGuide ?? widget.onCalculate,
              ),
              ActionChip(
                avatar: const Icon(Icons.favorite_border, size: 18),
                label: const Text('CPR & Choking'),
                onPressed: widget.onOpenGuide ?? widget.onCalculate,
              ),
              ActionChip(
                avatar: const Icon(Icons.thermostat_outlined, size: 18),
                label: const Text('Fever & Hydration'),
                onPressed: widget.onOpenGuide ?? widget.onCalculate,
              ),
              ActionChip(
                avatar: const Icon(Icons.personal_injury_outlined, size: 18),
                label: const Text('Sprains & Fractures'),
                onPressed: widget.onOpenGuide ?? widget.onCalculate,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  const _QuickActionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.iconColor,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final Color iconColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Material(
      color: color,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(icon, color: iconColor, size: 26),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: iconColor,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: textTheme.bodySmall?.copyWith(
                      color: iconColor.withValues(alpha: 0.8),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
