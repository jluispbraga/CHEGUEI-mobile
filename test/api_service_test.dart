import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:cheguei_mobile/services/api_service.dart';

void main() {
  group('ApiService.extractErrorMessage and ApiException', () {
    test('extracts error from JSON Map with "error" field', () {
      final response = http.Response('{"error": "Credenciais inválidas"}', 400);
      final msg = ApiService.extractErrorMessage(response, 'Fallback');
      expect(msg, 'Credenciais inválidas');
    });

    test('extracts detail from JSON Map with "detail" field', () {
      final response = http.Response('{"detail": "Não autorizado"}', 401);
      final msg = ApiService.extractErrorMessage(response, 'Fallback');
      expect(msg, 'Não autorizado');
    });

    test('extracts message from JSON Map with "message" field', () {
      final response = http.Response('{"message": "Recurso não encontrado"}', 404);
      final msg = ApiService.extractErrorMessage(response, 'Fallback');
      expect(msg, 'Recurso não encontrado');
    });

    test('falls back to fallback message when response body is HTML (e.g. 500 error)', () {
      final response = http.Response('<html><body>500 Internal Server Error</body></html>', 500);
      final msg = ApiService.extractErrorMessage(response, 'Erro no servidor');
      expect(msg, 'Erro no servidor');
    });

    test('falls back to fallback message when response body is plain text', () {
      final response = http.Response('Bad Gateway', 502);
      final msg = ApiService.extractErrorMessage(response, 'Erro de conexão');
      expect(msg, 'Erro de conexão');
    });

    test('falls back to fallback message when response body is empty', () {
      final response = http.Response('', 500);
      final msg = ApiService.extractErrorMessage(response, 'Erro inesperado');
      expect(msg, 'Erro inesperado');
    });

    test('falls back to fallback message when JSON Map has empty/null error values', () {
      final response = http.Response('{"other_key": 123}', 400);
      final msg = ApiService.extractErrorMessage(response, 'Erro padrão');
      expect(msg, 'Erro padrão');
    });

    test('ApiException holds message and statusCode correctly', () {
      const ex = ApiException('Erro customizado', 403);
      expect(ex.message, 'Erro customizado');
      expect(ex.statusCode, 403);
      expect(ex.toString(), 'Erro customizado');
    });
  });
}
