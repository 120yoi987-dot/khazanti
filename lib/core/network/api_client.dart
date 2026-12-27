import 'dart:async';

class ApiException implements Exception {
  final String message;
  final int? statusCode;

  ApiException(this.message, {this.statusCode});

  @override
  String toString() => 'ApiException: $message (Status: $statusCode)';
}

class ApiClient {
  static const String baseUrl = 'https://api.khazanti.app/v1';
  String? _authToken;

  void setAuthToken(String? token) {
    _authToken = token;
  }

  Map<String, String> get headers => {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        if (_authToken != null) 'Authorization': 'Bearer $_authToken',
      };

  Future<Map<String, dynamic>> get(String path, {Map<String, String>? queryParams}) async {
    await Future.delayed(const Duration(milliseconds: 300)); // Simulated network latency
    return {
      'status': 'success',
      'statusCode': 200,
    };
  }

  Future<Map<String, dynamic>> post(String path, Map<String, dynamic> body) async {
    await Future.delayed(const Duration(milliseconds: 400));
    return {
      'status': 'success',
      'statusCode': 201,
      'data': body,
    };
  }

  Future<Map<String, dynamic>> put(String path, Map<String, dynamic> body) async {
    await Future.delayed(const Duration(milliseconds: 350));
    return {
      'status': 'success',
      'statusCode': 200,
      'data': body,
    };
  }

  Future<Map<String, dynamic>> delete(String path) async {
    await Future.delayed(const Duration(milliseconds: 250));
    return {
      'status': 'success',
      'statusCode': 200,
    };
  }
}
