import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';

class ApiService {
  // Use http://10.0.2.2:8000 for Android emulator accessing local backend
  // Use http://127.0.0.1:8000 for web/iOS emulator
  static const String baseUrl = 'http://127.0.0.1:8000';

  static Future<Map<String, dynamic>> registerPatient(Map<String, dynamic> patientData) async {
    final response = await http.post(
      Uri.parse('$baseUrl/patients'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(patientData),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to register patient');
    }
  }

  static Future<Map<String, dynamic>> uploadAndScreen(String patientId, String filePath) async {
    var request = http.MultipartRequest('POST', Uri.parse('$baseUrl/screen/$patientId'));
    request.files.add(await http.MultipartFile.fromPath(
      'file',
      filePath,
      contentType: MediaType('image', 'jpeg'),
    ));

    var response = await request.send();
    if (response.statusCode == 200) {
      final respStr = await response.stream.bytesToString();
      return jsonDecode(respStr);
    } else {
      throw Exception('Failed to upload image or blurry image rejected');
    }
  }

  static Future<List<dynamic>> getTriageQueue() async {
    final response = await http.get(Uri.parse('$baseUrl/triage/queue'));
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to load triage queue');
    }
  }

  static Future<Map<String, dynamic>> getDashboardStats() async {
    final response = await http.get(Uri.parse('$baseUrl/dashboard/stats'));
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to load dashboard stats');
    }
  }
  
  static Future<String> chatWithAssistant(String query) async {
    final response = await http.post(
      Uri.parse('$baseUrl/chat'),
      body: {'query': query},
    );
    if (response.statusCode == 200) {
      return jsonDecode(response.body)['reply'];
    } else {
      throw Exception('Chatbot failed');
    }
  }
}
