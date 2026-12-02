import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl = "http://192.168.1.5:5000/api";

  // POST Request
  static Future<Map<String, dynamic>> post(String endPoint, Map<String, dynamic> data,) async {
    final response = await http.post(Uri.parse('$baseUrl$endPoint'),
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode(data),
    );

    return _handleResponse(response);
  }

  // GET Request
  static Future<Map<String, dynamic>> get(String endpoint, String token,) async {
    final response = await http.get(
      Uri.parse('$baseUrl$endpoint'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    return _handleResponse(response);
  }

  // Handle Response
  static Map<String, dynamic> _handleResponse(http.Response response,) {
    final data = jsonDecode(response.body);

    if (response.statusCode >= 200 &&
        response.statusCode < 300) {
      return data;
    }

    throw Exception(
      data['message'] ?? 'Something Went Wrong',
    );
  }
}