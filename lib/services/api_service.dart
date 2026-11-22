import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../models/quiz_question.dart';
import '../utils/constants.dart';

/// Exception whose toString() is a clean, user-facing message
/// (no "Exception: " prefix when shown in the UI).
class ApiException implements Exception {
  final String message;
  final int? statusCode;

  ApiException(this.message, {this.statusCode});

  @override
  String toString() => message;
}

class ApiService {
  final http.Client _client;

  ApiService({http.Client? client}) : _client = client ?? http.Client();

  Future<List<QuizQuestion>> generateQuiz(String domain, String difficulty) async {
    final url = Uri.parse('${AppConstants.apiBaseUrl}/generateQuiz');

    try {
      final response = await _client
          .post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({
          'domain': domain,
          'difficulty': difficulty,
        }),
      )
          .timeout(const Duration(seconds: AppConstants.apiTimeoutSeconds));

      // Decode as UTF-8 explicitly so non-ASCII characters are not garbled.
      final body = utf8.decode(response.bodyBytes);

      if (response.statusCode != 200) {
        throw ApiException(
          _extractErrorMessage(body, response.statusCode),
          statusCode: response.statusCode,
        );
      }

      final decoded = jsonDecode(body);
      if (decoded is! Map<String, dynamic>) {
        throw ApiException('Unexpected response format from the server.');
      }

      final questionsJson = decoded['questions'];
      if (questionsJson is! List || questionsJson.isEmpty) {
        throw ApiException(
            'The AI returned an empty list of questions. Please try again.');
      }

      return questionsJson
          .map((q) => QuizQuestion.fromJson(q as Map<String, dynamic>))
          .toList();
    } on ApiException {
      rethrow;
    } on TimeoutException {
      throw ApiException(
          'The request timed out. AI generation took too long. Please retry.');
    } on SocketException {
      throw ApiException(
          'No internet connection, or the backend is unreachable at ${AppConstants.apiBaseUrl}.');
    } on HandshakeException {
      throw ApiException(
          'SSL/Handshake error occurred while communicating with the server.');
    } on http.ClientException {
      throw ApiException(
          'A network error occurred. Please verify the backend API endpoint.');
    } on FormatException {
      throw ApiException('The server sent a response that could not be read.');
    } catch (e) {
      // e.g. a TypeError from QuizQuestion.fromJson on malformed data
      throw ApiException('Something went wrong while loading the quiz: $e');
    }
  }

  /// Pulls a readable message out of an error response body, if there is one.
  String _extractErrorMessage(String body, int statusCode) {
    try {
      final data = jsonDecode(body);
      if (data is Map<String, dynamic>) {
        final msg = data['message'] ?? data['error'];
        if (msg is String && msg.trim().isNotEmpty) {
          return msg;
        }
      }
    } catch (_) {
      // body wasn't JSON; fall through to the generic message
    }
    return 'Server returned an error (status $statusCode).';
  }
}