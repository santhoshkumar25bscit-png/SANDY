import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class DonationRecord {
  const DonationRecord({
    required this.id,
    required this.category,
    required this.itemTitle,
    required this.quantity,
    required this.unit,
    required this.pickupAddress,
    required this.contactPhone,
    required this.notes,
    required this.status,
    required this.createdAtIso,
  });

  final String id;
  final String category;
  final String itemTitle;
  final int quantity;
  final String unit;
  final String pickupAddress;
  final String contactPhone;
  final String notes;
  final String status;
  final String createdAtIso;

  Map<String, dynamic> toJson() => {
        'id': id,
        'category': category,
        'itemTitle': itemTitle,
        'quantity': quantity,
        'unit': unit,
        'pickupAddress': pickupAddress,
        'contactPhone': contactPhone,
        'notes': notes,
        'status': status,
        'createdAtIso': createdAtIso,
      };

  factory DonationRecord.fromJson(Map<String, dynamic> json) {
    return DonationRecord(
      id: json['id'] as String? ?? '',
      category: json['category'] as String? ?? 'Fresh Produce & Meals',
      itemTitle: json['itemTitle'] as String? ?? '',
      quantity: (json['quantity'] as num?)?.toInt() ?? 1,
      unit: json['unit'] as String? ?? 'packs',
      pickupAddress: json['pickupAddress'] as String? ?? '',
      contactPhone: json['contactPhone'] as String? ?? '',
      notes: json['notes'] as String? ?? '',
      status: json['status'] as String? ?? 'Pending Pickup',
      createdAtIso: json['createdAtIso'] as String? ?? '',
    );
  }
}

class DonationService {
  static const _keyDonations = 'freshaid_donations_v1';

  Future<List<DonationRecord>> getDonations() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_keyDonations);
    if (raw == null || raw.isEmpty) return const [];
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((item) => DonationRecord.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<void> addDonation(DonationRecord record) async {
    final existing = await getDonations();
    final updated = [record, ...existing];
    await _saveAll(updated);
  }

  Future<void> updateDonationStatus(String id, String status) async {
    final existing = await getDonations();
    final updated = existing.map((item) {
      if (item.id != id) return item;
      return DonationRecord(
        id: item.id,
        category: item.category,
        itemTitle: item.itemTitle,
        quantity: item.quantity,
        unit: item.unit,
        pickupAddress: item.pickupAddress,
        contactPhone: item.contactPhone,
        notes: item.notes,
        status: status,
        createdAtIso: item.createdAtIso,
      );
    }).toList();
    await _saveAll(updated);
  }

  Future<void> deleteDonation(String id) async {
    final existing = await getDonations();
    final updated = existing.where((item) => item.id != id).toList();
    await _saveAll(updated);
  }

  Future<void> _saveAll(List<DonationRecord> records) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _keyDonations,
      jsonEncode(records.map((item) => item.toJson()).toList()),
    );
  }
}
