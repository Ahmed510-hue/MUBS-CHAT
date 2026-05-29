import 'dart:io';
import 'dart:convert';
import 'package:http/http.dart' as http;

class AIService {
  static const String _apiKey = 'AIzaSyDg8cXFrnQ_QpOjC_wqpZk2S5pLhu5YLF4';
  static const String _baseUrl =
      'https://generativelanguage.googleapis.com/v1/models';
  static const String _model = 'gemini-2.0-flash';

  Future<String> sendMessage(String message) async {
    try {
      final url = Uri.parse(
        '$_baseUrl/$_model:generateContent?key=$_apiKey',
      );

      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'contents': [
            {
              'parts': [
                {'text': message},
              ],
            },
          ],
          'generationConfig': {
            'temperature': 0.7,
            'topK': 40,
            'topP': 0.95,
            'maxOutputTokens': 2048,
          },
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['candidates'] != null && data['candidates'].isNotEmpty) {
          return data['candidates'][0]['content']['parts'][0]['text'];
        }
        return 'I apologize, but I couldn\'t generate a response. Please try again.';
      } else {
        return 'Error: ${response.statusCode} - ${response.body}';
      }
    } catch (e) {
      return 'Error: ${e.toString()}';
    }
  }

  Future<String> analyzeImage(File imageFile, String prompt) async {
    try {
      final imageBytes = await imageFile.readAsBytes();
      final base64Image = base64Encode(imageBytes);

      final url = Uri.parse(
        '$_baseUrl/$_model:generateContent?key=$_apiKey',
      );

      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'contents': [
            {
              'parts': [
                {
                  'text': prompt.isEmpty
                      ? 'Analyze this image in detail. If it contains text, equations, diagrams, or study material, explain what you see and help the student understand it.'
                      : prompt,
                },
                {
                  'inline_data': {
                    'mime_type': 'image/jpeg',
                    'data': base64Image,
                  },
                },
              ],
            },
          ],
          'generationConfig': {
            'temperature': 0.7,
            'topK': 40,
            'topP': 0.95,
            'maxOutputTokens': 2048,
          },
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['candidates'] != null && data['candidates'].isNotEmpty) {
          return data['candidates'][0]['content']['parts'][0]['text'];
        }
        return 'I couldn\'t analyze the image. Please try again.';
      } else {
        return 'Error analyzing image: ${response.statusCode} - ${response.body}';
      }
    } catch (e) {
      return 'Error analyzing image: ${e.toString()}';
    }
  }

  Future<String> chatWithHistory(
    List<Map<String, dynamic>> history,
    String newMessage,
  ) async {
    try {
      final url = Uri.parse(
        '$_baseUrl/$_model:generateContent?key=$_apiKey',
      );

      // Convert history to API format
      final contents = history.map((msg) {
        return {
          'role': msg['isUser'] ? 'user' : 'model',
          'parts': [
            {'text': msg['content']},
          ],
        };
      }).toList();

      // Add new message
      contents.add({
        'role': 'user',
        'parts': [
          {'text': newMessage},
        ],
      });

      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'contents': contents,
          'generationConfig': {
            'temperature': 0.7,
            'topK': 40,
            'topP': 0.95,
            'maxOutputTokens': 2048,
          },
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['candidates'] != null && data['candidates'].isNotEmpty) {
          return data['candidates'][0]['content']['parts'][0]['text'];
        }
        return 'I apologize, but I couldn\'t generate a response. Please try again.';
      } else {
        return 'Error: ${response.statusCode} - ${response.body}';
      }
    } catch (e) {
      return 'Error: ${e.toString()}';
    }
  }
}
