import 'package:flutter_test/flutter_test.dart';
import 'package:cheguei_mobile/models/employee.dart';

void main() {
  test('Employee lê o formato da API e sobrevive à ida e volta pela sessão', () {
    final fromApi = Employee.fromJson({
      'id': 93, 'is_active': true,
      'user': {'id': 108, 'username': 'ana', 'name': 'Ana App'},
      'enterprise': {'id': 105, 'name': 'Empresa App'},
    });
    final restored = Employee.fromJson(fromApi.toJson());
    expect(restored.name, 'Ana App');
    expect(restored.username, 'ana');
    expect(restored.enterprise, 'Empresa App');
  });
}
