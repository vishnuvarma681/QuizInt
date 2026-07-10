import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../models/quiz_question.dart';
import '../utils/constants.dart';

class ApiService {
  final http.Client _client;

  ApiService({http.Client? client}) : _client = client ?? http.Client();

  Future<List<QuizQuestion>> generateQuiz(String domain, String difficulty) async {
    final url = Uri.parse('${AppConstants.apiBaseUrl}/generateQuiz');
    
    try {
      final response = await _client.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({
          'domain': domain,
          'difficulty': difficulty,
        }),
      ).timeout(const Duration(seconds: AppConstants.apiTimeoutSeconds));

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = jsonDecode(response.body);
        final List<dynamic> questionsJson = responseData['questions'] ?? [];
        
        if (questionsJson.isEmpty) {
          throw Exception('The AI returned an empty list of questions. Please try again.');
        }

        return questionsJson
            .map((q) => QuizQuestion.fromJson(q as Map<String, dynamic>))
            .toList();
      } else {
        // Try parsing error message from server
        try {
          final Map<String, dynamic> errData = jsonDecode(response.body);
          final String errMsg = errData['message'] ?? 'Failed to generate quiz from server.';
          throw Exception(errMsg);
        } catch (_) {
          throw Exception('Server returned an error status: ${response.statusCode}');
        }
      }
    } on SocketException {
      throw Exception('No internet connection. Please verify your connection and check if the backend is running at ${AppConstants.apiBaseUrl}.');
    } on HandshakeException {
      throw Exception('SSL/Handshake exception occurred while communicating with the server.');
    } on http.ClientException {
      throw Exception('A client network error occurred. Please verify the backend API endpoint.');
    } catch (e) {
      if (e.toString().contains('TimeoutException')) {
        throw Exception('The request timed out. AI generation took too long. Please retry.');
      }
      rethrow;
    }
  }
}
