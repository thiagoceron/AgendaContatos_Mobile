import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

class InvertextoService {
  final String _token = "22308|teYtXQA1AfWrypSwNrfar3NkzejIkkq5";

  Future<Map<String, dynamic>> validadorEmail(String email) async {
    try {
      final uri = Uri.parse(
          "https://api.invertexto.com/v1/email-validator/$email?token=$_token");

      final response = await http.get(uri);

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('Erro ${response.statusCode} : ${response.body}');
      }
    } on SocketException {
      throw Exception('Erro de conexão com a internet.');
    } catch (e) {
      rethrow;
    }
  }
}