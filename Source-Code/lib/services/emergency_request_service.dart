import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class EmergencyRequestRecord {
  const EmergencyRequestRecord({
    required this.id,
    required this.title,
    required this.category,
    required this.urgency,
    required this.neededQuantity,
    required this.location,
    required this.contactPhone,
    required this.details,
    required this.status,
    required this.createdAtIso,
  });

  final String id;
  final String title;
  final String category;
  final String urgency;
  final String neededQuantity;
  final String location;
  final String contactPhone;
  final String details;
  final String status;
  final String createdAtIso;

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'category': category,
        'urgency': urgency,
        'neededQuantity': neededQuantity,
        'location': location,
        'contactPhone': contactPhone,
        'details': details,
        'status': status,
        'createdAtIso': createdAtIso,
      };

  factory EmergencyRequestRecord.fromJson(Map<String, dynamic> json) {
    return EmergencyRequestRecord(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      category: json['category'] as String? ?? 'First Aid Kits',
      urgency: json['urgency'] as String? ?? 'Critical',
      neededQuantity: json['neededQuantity'] as String? ?? '10 units',
      location: json['location'] as String? ?? '',
      contactPhone: json['contactPhone'] as String? ?? '',
      details: json['details'] as String? ?? '',
      status: json['status'] as String? ?? 'Open',
      createdAtIso: json['createdAtIso'] as String? ?? '',
    );
  }
}

class EmergencyRequestService {
  static const _keyRequests = 'freshaid_emergency_requests_v1';

  Future<List<EmergencyRequestRecord>> getRequests() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_keyRequests);
    if (raw == null || raw.isEmpty) return const [];
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((item) => EmergencyRequestRecord.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<void> addRequest(EmergencyRequestRecord record) async {
    final existing = await getRequests();
    await _saveAll([record, ...existing]);
  }

  Future<void> markFulfilled(String id) async {
    final existing = await getRequests();
    final updated = existing.map((item) {
      if (item.id != id) return item;
      return EmergencyRequestRecord(
        id: item.id,
        title: item.title,
        category: item.category,
        urgency: item.urgency,
        neededQuantity: item.neededQuantity,
        location: item.location,
        contactPhone: item.contactPhone,
        details: item.details,
        status: 'Fulfilled',
        createdAtIso: item.createdAtIso,
      );
    }).toList();
    await _saveAll(updated);
  }

  Future<void> deleteRequest(String id) async {
    final existing = await getRequests();
    await _saveAll(existing.where((item) => item.id != id).toList());
  }

  Future<void> _saveAll(List<EmergencyRequestRecord> records) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _keyRequests,
      jsonEncode(records.map((item) => item.toJson()).toList()),
    );
  }
}
