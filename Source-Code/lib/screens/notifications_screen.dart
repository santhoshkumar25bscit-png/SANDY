import 'package:material_ui/material_ui.dart';

import '../services/expiry_notification_service.dart';
import 'expiry_tracker_screen.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key, this.notificationService});

  final ExpiryNotificationService? notificationService;

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  late final ExpiryNotificationService _service =
      widget.notificationService ?? ExpiryNotificationService();
  List<ExpiryAlert> _alerts = const [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadAlerts();
  }

  Future<void> _loadAlerts() async {
    final alerts = await _service.getActiveAlerts();
    if (!mounted) return;
    setState(() {
      _alerts = alerts;
      _isLoading = false;
    });
  }

  Future<void> _dismiss(ExpiryAlert alert) async {
    await _service.dismissAlert(alert.id);
    await _loadAlerts();
  }

  Future<void> _clearAll() async {
    await _service.clearAll(_alerts.map((a) => a.id).toList());
    await _loadAlerts();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final textTheme = theme.textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Expiry Alerts'),
        actions: [
          if (_alerts.isNotEmpty)
            TextButton(
              onPressed: _clearAll,
              child: const Text('Clear All'),
            ),
        ],
      ),
      body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _alerts.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.notifications_none_rounded,
                            size: 52,
                            color: colors.primary,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'All Clear!',
                            style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'No expired or soon-to-expire donation alerts right now.',
                            textAlign: TextAlign.center,
                            style: textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                    itemCount: _alerts.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final alert = _alerts[index];
                      final isExpired = alert.severity == AlertSeverity.expired;
                      final bg = isExpired ? colors.errorContainer : colors.tertiaryContainer;
                      final fg = isExpired ? colors.onErrorContainer : colors.onTertiaryContainer;

                      return Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: colors.surfaceContainerLow,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: colors.outlineVariant.withValues(alpha: 0.5)),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: bg,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                isExpired
                                    ? Icons.error_outline_rounded
                                    : Icons.schedule_rounded,
                                color: fg,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    alert.title,
                                    style: textTheme.titleSmall?.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    alert.message,
                                    style: textTheme.bodySmall?.copyWith(
                                      color: colors.onSurfaceVariant,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    children: [
                                      TextButton(
                                        onPressed: () {
                                          Navigator.of(context).push(
                                            MaterialPageRoute<void>(
                                              builder: (_) => const ExpiryTrackerScreen(),
                                            ),
                                          );
                                        },
                                        child: const Text('View Tracker'),
                                      ),
                                      TextButton(
                                        onPressed: () => _dismiss(alert),
                                        child: const Text('Dismiss'),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
      ),
    );
  }
}
