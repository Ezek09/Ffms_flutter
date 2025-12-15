import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class PondSupplyProvider with ChangeNotifier {
  // State
  List<Map<String, dynamic>> _supplies = [];
  bool _isLoading = false;

  // Getters
  List<Map<String, dynamic>> get supplies => _supplies;
  bool get isLoading => _isLoading;

  // Base URL
  final String baseUrl = 'http://127.0.0.1:8000/api';

  // Headers helper
  Map<String, String> _headers(String token) {
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  // Safe parsers
  int _parseInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is double) return value.toInt();
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }

  double _parseDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }

  String _parseString(dynamic value) {
    if (value == null) return '';
    return value.toString();
  }

  // ================================
  // FETCH WORKER SUPPLIES
  // ================================
  Future<void> fetchMySupplies(int workerId, String token) async {
    _isLoading = true;
    notifyListeners();

    try {
      final url = Uri.parse('$baseUrl/pond-supplies?worker_id=$workerId');
      print('🔍 Fetching: $url');

      final response = await http.get(url, headers: _headers(token));

      print('📥 Status: ${response.statusCode}');
      print('📥 Response: ${response.body}');

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);

        _supplies = data.map((item) {
          // Parse each field safely
          return {
            'id': _parseInt(item['id']),
            'workerId': _parseInt(item['worker_id']),
            'pondId': _parseInt(item['pond_id']),
            'item': _parseString(item['item']),
            'quantity': _parseDouble(item['quantity']),
            'unitPrice': _parseDouble(item['unit_price']),
            'status': _parseString(item['status']).toLowerCase(),
            // Handle nested pond object
            'pondName': item['pond'] != null
                ? _parseString(item['pond']['name'])
                : '-',
          };
        }).toList();

        print('✅ Successfully loaded ${_supplies.length} supplies');
      } else {
        print('❌ Error: ${response.statusCode}');
        _supplies = [];
      }
    } catch (e, stack) {
      print('❌ fetchMySupplies error: $e');
      print('❌ Stack: $stack');
      _supplies = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ================================
  // REQUEST NEW SUPPLY
  // ================================
  Future<bool> requestSupply({
    required int workerId,
    required int pondId,
    required String item,
    required int quantity,
    required String token,
  }) async {
    try {
      final url = Uri.parse('$baseUrl/pond-supplies');

      final body = json.encode({
        'worker_id': workerId,
        'pond_id': pondId,
        'item': item,
        'quantity': quantity,
      });

      print('📤 Requesting: $url');
      print('📤 Body: $body');

      final response = await http.post(
        url,
        headers: _headers(token),
        body: body,
      );

      print('📥 Status: ${response.statusCode}');
      print('📥 Response: ${response.body}');

      if (response.statusCode == 201 || response.statusCode == 200) {
        print('✅ Supply request created');
        return true;
      } else {
        print('❌ Failed: ${response.statusCode}');
        return false;
      }
    } catch (e) {
      print('❌ requestSupply error: $e');
      return false;
    }
  }
}
