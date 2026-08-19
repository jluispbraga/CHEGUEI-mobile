import 'package:flutter_test/flutter_test.dart';
import 'package:cheguei_mobile/models/employee_beat.dart';

void main() {
  group('EmployeeBeat.fromJson', () {
    test('parses valid ISO-8601 created_at correctly', () {
      final json = {
        'id': 1,
        'employee': 10,
        'date': '2026-08-19',
        'beat': {'id': 2, 'type': 'en', 'type_display': 'Entrada'},
        'latitude': -3.1190275,
        'longitude': -60.0217314,
        'created_at': '2026-08-19T08:00:00.000Z',
      };

      final employeeBeat = EmployeeBeat.fromJson(json);
      expect(employeeBeat.id, 1);
      expect(employeeBeat.employeeId, 10);
      expect(employeeBeat.date, '2026-08-19');
      expect(employeeBeat.beat.type, 'en');
      expect(employeeBeat.createdAt, isA<DateTime>());
      expect(employeeBeat.isEntry, isTrue);
    });

    test('handles null created_at without crashing', () {
      final json = {
        'id': 1,
        'employee': 10,
        'date': '2026-08-19',
        'beat': {'id': 2, 'type': 'en', 'type_display': 'Entrada'},
        'created_at': null,
      };

      final employeeBeat = EmployeeBeat.fromJson(json);
      expect(employeeBeat.id, 1);
      expect(employeeBeat.createdAt, isA<DateTime>());
    });

    test('handles invalid date format string in created_at without crashing', () {
      final json = {
        'id': 1,
        'employee': {'id': 10},
        'date': '2026-08-19',
        'beat': {'id': 2, 'type': 'ex', 'type_display': 'Saída'},
        'created_at': 'invalid-date-string',
      };

      final employeeBeat = EmployeeBeat.fromJson(json);
      expect(employeeBeat.id, 1);
      expect(employeeBeat.createdAt, isA<DateTime>());
      expect(employeeBeat.isEntry, isFalse);
    });
  });
}
