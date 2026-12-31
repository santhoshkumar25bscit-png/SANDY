import 'package:shared_preferences/shared_preferences.dart';

import 'medicine_donation_service.dart';

enum AlertSeverity { expired, expiringSoon }

class ExpiryAlert {
  const ExpiryAlert({
    required this.id,
    required this.title,
    required this.message,
    required this.expiryDate,
    required this.severity,
  });

  final String id;
  final String title;
  final String message;
  final String expiryDate;
  final AlertSeverity severity;
}

class ExpiryNotificationService {
  ExpiryNotificationService({MedicineDonationService? medicineService})
      : _medicineService = medicineService ?? MedicineDonationService();

  static const _keyDismissedIds = 'freshaid_dismissed_expiry_alerts';
  final MedicineDonationService _medicineService;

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

  Future<List<ExpiryAlert>> getActiveAlerts() async {
    final prefs = await SharedPreferences.getInstance();
    final dismissed = (prefs.getStringList(_keyDismissedIds) ?? const []).toSet();
    final medicines = await _medicineService.getMedicines();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final soonCutoff = today.add(const Duration(days: 90));

    final alerts = <ExpiryAlert>[];
    for (final item in medicines) {
      if (dismissed.contains(item.id)) continue;
      final expiry = _parseExpiry(item.expiryDate);
      if (expiry == null) continue;

      if (expiry.isBefore(today)) {
        alerts.add(
          ExpiryAlert(
            id: item.id,
            title: '${item.medicineName} has expired',
            message: 'Qty ${item.quantity} • Remove or quarantine this batch.',
            expiryDate: item.expiryDate,
            severity: AlertSeverity.expired,
          ),
        );
      } else if (!expiry.isAfter(soonCutoff)) {
        alerts.add(
          ExpiryAlert(
            id: item.id,
            title: '${item.medicineName} expires soon',
            message: 'Qty ${item.quantity} • Prioritize dispatch before ${item.expiryDate}.',
            expiryDate: item.expiryDate,
            severity: AlertSeverity.expiringSoon,
          ),
        );
      }
    }
    return alerts;
  }

  Future<void> dismissAlert(String id) async {
    final prefs = await SharedPreferences.getInstance();
    final dismissed = prefs.getStringList(_keyDismissedIds) ?? const [];
    if (!dismissed.contains(id)) {
      await prefs.setStringList(_keyDismissedIds, [...dismissed, id]);
    }
  }

  Future<void> clearAll(List<String> ids) async {
    final prefs = await SharedPreferences.getInstance();
    final dismissed = (prefs.getStringList(_keyDismissedIds) ?? const []).toSet()..addAll(ids);
    await prefs.setStringList(_keyDismissedIds, dismissed.toList());
  }
}
