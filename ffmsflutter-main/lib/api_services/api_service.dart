import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../models/assignment_model.dart';
import '../models/task_model.dart';
import '../models/breeder_log_model.dart';
import '../models/water_param_model.dart';

class ApiService {
  final String baseUrl = "http://localhost:8000/api";
  final Duration timeout = const Duration(seconds: 30);

  Map<String, String> _authHeaders(String token) => {
    "Authorization": "Bearer $token",
    "Accept": "application/json",
    "Content-Type": "application/json",
  };

  Map<String, String> _commonHeaders() => {
    "Content-Type": "application/json",
    "Accept": "application/json",
  };

  void _handleError(http.Response response) {
    print('API Error: ${response.statusCode}');
    print(' Response: ${response.body}');

    if (response.statusCode >= 400) {
      try {
        final body = jsonDecode(response.body);
        final message = body['message'] ?? body['error'] ?? 'Request failed';
        throw Exception('Error ${response.statusCode}: $message');
      } catch (e) {
        throw Exception('Error ${response.statusCode}: ${response.body}');
      }
    }
  }

  Future<Map<String, dynamic>> login(String username, String password) async {
    try {
      final res = await http
          .post(
            Uri.parse("$baseUrl/login"),
            headers: _commonHeaders(),
            body: jsonEncode({"username": username, "password": password}),
          )
          .timeout(timeout);

      if (res.statusCode == 200 || res.statusCode == 201) {
        return jsonDecode(res.body) as Map<String, dynamic>;
      } else {
        _handleError(res);
        return {};
      }
    } catch (e) {
      throw Exception('Login failed: $e');
    }
  }

  Future<Map<String, dynamic>> register(Map<String, dynamic> data) async {
    try {
      final res = await http
          .post(
            Uri.parse("$baseUrl/register"),
            headers: _commonHeaders(),
            body: jsonEncode(data),
          )
          .timeout(timeout);

      if (res.statusCode == 200 || res.statusCode == 201) {
        return jsonDecode(res.body) as Map<String, dynamic>;
      } else {
        _handleError(res);
        return {};
      }
    } catch (e) {
      throw Exception('Register failed: $e');
    }
  }

  Future<List<AssignmentModel>> getAssignedPonds(
    int userId,
    String token,
  ) async {
    try {
      final res = await http
          .get(
            Uri.parse("$baseUrl/assignments/worker/$userId"),
            headers: _authHeaders(token),
          )
          .timeout(timeout);

      if (res.statusCode == 200) {
        final body = jsonDecode(res.body);
        final List<dynamic> pondsList = body is List
            ? body
            : (body['data'] is List
                  ? body['data']
                  : (body['assignments'] ?? []));

        final assignments = <AssignmentModel>[];
        for (var json in pondsList) {
          if (json is Map<String, dynamic>) {
            assignments.add(AssignmentModel.fromJson(json));
          }
        }
        return assignments;
      } else {
        _handleError(res);
        return [];
      }
    } catch (e) {
      throw Exception("Failed to fetch assigned ponds: $e");
    }
  }

  Future<Map<String, dynamic>?> fetchReports(String token) async {
    try {
      final res = await http
          .get(Uri.parse("$baseUrl/reports"), headers: _authHeaders(token))
          .timeout(timeout);

      if (res.statusCode == 200) {
        return jsonDecode(res.body);
      } else {
        _handleError(res);
        return null;
      }
    } catch (e) {
      throw Exception("Failed to fetch reports: $e");
    }
  }

  Future<bool> submitReport(
    Map<String, dynamic> payload,
    String token, {
    File? imageFile,
  }) async {
    try {
      var uri = Uri.parse("$baseUrl/reports");

      if (imageFile != null) {
        var request = http.MultipartRequest('POST', uri);
        request.headers['Authorization'] = 'Bearer $token';
        request.fields.addAll(
          payload.map((key, value) => MapEntry(key, value.toString())),
        );
        request.files.add(
          await http.MultipartFile.fromPath('image', imageFile.path),
        );

        var response = await request.send();
        final respStr = await response.stream.bytesToString();

        print("📤 Submit Report Response: ${response.statusCode} | $respStr");
        return response.statusCode == 200 || response.statusCode == 201;
      } else {
        final res = await http
            .post(uri, headers: _authHeaders(token), body: jsonEncode(payload))
            .timeout(timeout);

        print("📤 Submit Report Response: ${res.statusCode} | ${res.body}");
        return res.statusCode == 200 || res.statusCode == 201;
      }
    } catch (e) {
      throw Exception("Failed to submit report: $e");
    }
  }

  Future<List<TaskModel>> getPondTasks(
    int pondId,
    int workerId,
    String token,
  ) async {
    try {
      final url = "$baseUrl/tasks/ponds?pond_id=$pondId&user_id=$workerId";
      final res = await http
          .get(Uri.parse(url), headers: _authHeaders(token))
          .timeout(timeout);

      if (res.statusCode == 200) {
        final jsonData = jsonDecode(res.body);
        final List tasksList = jsonData is List
            ? jsonData
            : (jsonData['data'] ?? []);
        return tasksList
            .map((e) => TaskModel.fromJson(e))
            .whereType<TaskModel>()
            .toList();
      } else {
        _handleError(res);
        return [];
      }
    } catch (e) {
      throw Exception("Failed to fetch tasks: $e");
    }
  }

  Future<bool> markTaskCompleted(int pondTaskId, String token) async {
    try {
      final url = "$baseUrl/pond-tasks/$pondTaskId/status";

      print('📤 Marking task complete: $url');

      final res = await http
          .put(
            Uri.parse(url),
            headers: _authHeaders(token),
            body: jsonEncode({"status": "completed"}),
          )
          .timeout(timeout);

      print('✅ Mark Complete Response: ${res.statusCode} | ${res.body}');

      if (res.statusCode == 200) {
        return true;
      } else {
        _handleError(res);
        return false;
      }
    } catch (e) {
      print('❌ Mark Complete Error: $e');
      throw Exception("Failed to mark task completed: $e");
    }
  }

  Future<List<BreederLog>> fetchBreederLogs(int pondId, String token) async {
    try {
      final res = await http
          .get(
            Uri.parse("$baseUrl/breederlogs?pond_id=$pondId"),
            headers: _authHeaders(token),
          )
          .timeout(timeout);
      if (res.statusCode == 200) {
        final body = jsonDecode(res.body);
        final List logsList = body is List ? body : (body['data'] ?? []);
        return logsList
            .map((e) => BreederLog.fromJson(e))
            .whereType<BreederLog>()
            .toList();
      } else {
        _handleError(res);
        return [];
      }
    } catch (e) {
      throw Exception("Failed to fetch breeder logs: $e");
    }
  }

  Future<bool> addBreederLog(BreederLog log, String token) async {
    try {
      final res = await http
          .post(
            Uri.parse("$baseUrl/breederlogs"),
            headers: _authHeaders(token),
            body: jsonEncode(log.toJson()),
          )
          .timeout(timeout);
      return res.statusCode == 200 || res.statusCode == 201;
    } catch (e) {
      throw Exception("Failed to add breeder log: $e");
    }
  }

  Future<bool> addTransfer(Map<String, dynamic> payload, String token) async {
    try {
      final res = await http
          .post(
            Uri.parse("$baseUrl/worker/transfers"),
            headers: _authHeaders(token),
            body: jsonEncode(payload),
          )
          .timeout(timeout);
      if (res.statusCode == 200 || res.statusCode == 201) {
        return true;
      } else {
        _handleError(res);
        return false;
      }
    } catch (e) {
      throw Exception("Failed to create transfer: $e");
    }
  }

  Future<List<WaterParameter>> getWaterParameters(
    int pondId,
    String token,
  ) async {
    try {
      print('🔍 Fetching water params for pond: $pondId');

      final res = await http
          .get(
            Uri.parse("$baseUrl/water-parameters?pond_id=$pondId"),
            headers: _authHeaders(token),
          )
          .timeout(timeout);

      if (res.statusCode == 200) {
        final Map<String, dynamic> body = jsonDecode(res.body);
        final List<dynamic> ponds = body['data'] ?? [];

        final List<WaterParameter> allParameters = [];

        for (var pond in ponds) {
          if (pond['pond_id'] == pondId) {
            final List<dynamic> parameters = pond['parameters'] ?? [];

            for (var param in parameters) {
              allParameters.add(
                WaterParameter(
                  pondId: pondId,
                  month: _parseInt(param['month']),
                  week: _parseInt(param['week']),
                  temperature: _parseDouble(param['temperature']),
                  ph: _parseDouble(param['ph']),
                  doLevel: _parseDouble(param['do']),
                  nitrate: _parseDouble(param['nitrate']),
                ),
              );
            }
          }
        }

        print(' Found ${allParameters.length} parameters');
        return allParameters;
      } else {
        _handleError(res);
        return [];
      }
    } catch (e) {
      print(' Error: $e');
      throw Exception("Failed to fetch water parameters: $e");
    }
  }

  Future<bool> addWaterParameter(WaterParameter param, String token) async {
    try {
      final res = await http
          .post(
            Uri.parse("$baseUrl/water-parameters"),
            headers: _authHeaders(token),
            body: jsonEncode(param.toJson()),
          )
          .timeout(timeout);
      return res.statusCode == 200 || res.statusCode == 201;
    } catch (e) {
      throw Exception("Failed to add water parameter: $e");
    }
  }

  int _parseInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is String) return int.tryParse(value) ?? 0;
    if (value is double) return value.toInt();
    return 0;
  }

  double _parseDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }

  Future<Map<String, dynamic>?> getWorkerReports(
    int workerId,
    String token,
  ) async {
    try {
      final res = await http
          .get(
            Uri.parse("$baseUrl/reports?worker_id=$workerId"),
            headers: _authHeaders(token),
          )
          .timeout(timeout);

      print(' Worker Reports Status: ${res.statusCode}');
      print(' Worker Reports Response: ${res.body}');

      if (res.statusCode == 200) {
        return jsonDecode(res.body);
      } else {
        _handleError(res);
        return null;
      }
    } catch (e) {
      print('❌ Error: $e');
      throw Exception("Failed to fetch worker reports: $e");
    }
  }

  Future<List<dynamic>?> getWorkerPondSupplies(
    int workerId,
    String token,
  ) async {
    try {
      final res = await http
          .get(
            Uri.parse("$baseUrl/pond-supplies?worker_id=$workerId"),
            headers: _authHeaders(token),
          )
          .timeout(timeout);

      print(' Pond Supplies Status: ${res.statusCode}');
      print(' Pond Supplies Response: ${res.body}');

      if (res.statusCode == 200) {
        return jsonDecode(res.body) as List<dynamic>;
      } else {
        _handleError(res);
        return null;
      }
    } catch (e) {
      print('❌ Error: $e');
      throw Exception("Failed to fetch pond supplies: $e");
    }
  }

  Future<Map<String, dynamic>?> requestPondSupply(
    Map<String, dynamic> data,
    String token,
  ) async {
    try {
      final res = await http
          .post(
            Uri.parse("$baseUrl/pond-supplies"),
            headers: _authHeaders(token),
            body: jsonEncode(data),
          )
          .timeout(timeout);

      print(' Request Pond Supply Status: ${res.statusCode}');
      print(' Request Pond Supply Response: ${res.body}');

      if (res.statusCode == 201 || res.statusCode == 200) {
        return jsonDecode(res.body);
      } else {
        _handleError(res);
        return null;
      }
    } catch (e) {
      print(' Error: $e');
      throw Exception("Failed to request pond supply: $e");
    }
  }
}
