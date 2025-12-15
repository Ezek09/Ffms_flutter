import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../models/fish_stock_model.dart';

class FishStockProvider with ChangeNotifier {
  List<FishStock> _stocks = [];
  bool _isLoading = false;

  List<FishStock> get stocks => _stocks;
  bool get isLoading => _isLoading;

  void setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void setStocks(List<FishStock> stocks) {
    _stocks = stocks;
    notifyListeners();
  }

  void addLocalStock(FishStock stock) {
    _stocks.add(stock);
    notifyListeners();
  }

  // -----------------------
  // Add Fish to pond (API example)
  // -----------------------
  Future<void> addFish({
    required int pondId,
    required int quantity,
    required DateTime actionDate,
    required String token,
  }) async {
    setLoading(true);

    try {
      // Example API endpoint
      final url = Uri.parse('https://your-api.com/api/ponds/$pondId/fish');

      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'quantity': quantity,
          'action_date': actionDate.toIso8601String(),
        }),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(response.body);

        // Convert response to FishStock and add locally
        final newFish = FishStock.fromJson(data);
        addLocalStock(newFish);
      } else {
        throw Exception('Failed to add fish: ${response.body}');
      }
    } catch (e) {
      rethrow;
    } finally {
      setLoading(false);
    }
  }
}
