import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class MedicineDonationRecord {
  const MedicineDonationRecord({
    required this.id,
    required this.medicineName,
    required this.dosageForm,
    required this.quantity,
    required this.expiryDate,
    required this.storageType,
    required this.pickupAddress,
    required this.status,
    required this.createdAtIso,
  });

  final String id;
  final String medicineName;
  final String dosageForm;
  final int quantity;
  final String expiryDate;
  final String storageType;
  final String pickupAddress;
  final String status;
  final String createdAtIso;

  Map<String, dynamic> toJson() => {
        'id': id,
        'medicineName': medicineName,
        'dosageForm': dosageForm,
        'quantity': quantity,
        'expiryDate': expiryDate,
        'storageType': storageType,
        'pickupAddress': pickupAddress,
        'status': status,
        'createdAtIso': createdAtIso,
      };

  factory MedicineDonationRecord.fromJson(Map<String, dynamic> json) {
    return MedicineDonationRecord(
      id: json['id'] as String? ?? '',
      medicineName: json['medicineName'] as String? ?? '',
      dosageForm: json['dosageForm'] as String? ?? 'Tablets',
      quantity: (json['quantity'] as num?)?.toInt() ?? 1,
      expiryDate: json['expiryDate'] as String? ?? '',
      storageType: json['storageType'] as String? ?? 'Room Temp',
      pickupAddress: json['pickupAddress'] as String? ?? '',
      status: json['status'] as String? ?? 'Pending Check',
      createdAtIso: json['createdAtIso'] as String? ?? '',
    );
  }
}

class MedicineDonationService {
  static const _keyMedicines = 'freshaid_medicine_donations_v1';

  Future<List<MedicineDonationRecord>> getMedicines() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_keyMedicines);
    if (raw == null || raw.isEmpty) return const [];
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((item) => MedicineDonationRecord.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<void> addMedicine(MedicineDonationRecord record) async {
    final existing = await getMedicines();
    await _saveAll([record, ...existing]);
  }

  Future<void> updateStatus(String id, String status) async {
    final existing = await getMedicines();
    final updated = existing.map((item) {
      if (item.id != id) return item;
      return MedicineDonationRecord(
        id: item.id,
        medicineName: item.medicineName,
        dosageForm: item.dosageForm,
        quantity: item.quantity,
        expiryDate: item.expiryDate,
        storageType: item.storageType,
        pickupAddress: item.pickupAddress,
        status: status,
        createdAtIso: item.createdAtIso,
      );
    }).toList();
    await _saveAll(updated);
  }

  Future<void> deleteMedicine(String id) async {
    final existing = await getMedicines();
    await _saveAll(existing.where((item) => item.id != id).toList());
  }

  Future<void> _saveAll(List<MedicineDonationRecord> records) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _keyMedicines,
      jsonEncode(records.map((item) => item.toJson()).toList()),
    );
  }
}
