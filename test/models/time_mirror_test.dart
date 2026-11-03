import 'package:flutter_test/flutter_test.dart';
import 'package:cheguei_mobile/models/journey_record.dart';
import 'package:cheguei_mobile/models/time_mirror.dart';
import 'package:cheguei_mobile/utils/time_format.dart';

MirrorDay day(Map<String, dynamic> overrides) => MirrorDay.fromJson({
      'date': '2026-11-02', 'is_weekend': false, 'expected_hours': 8.0, 'worked_hours': 0.0,
      'check_in': null, 'lunch_start': null, 'lunch_end': null, 'check_out': null,
      'extra_50': 0.0, 'extra_100': 0.0, 'absence': 0.0, 'delay': 0.0,
      ...overrides,
    });

void main() {
  final now = DateTime(2026, 11, 3, 10, 0);

  group('JourneyRecord.nextPunch', () {
    JourneyRecord record({String? ci, String? ls, String? le, String? co}) =>
        JourneyRecord(id: 1, date: '2026-11-03', checkIn: ci, lunchStart: ls, lunchEnd: le, checkOut: co);

    test('segue a ordem da API, com a 2ª batida provisória', () {
      expect(record().nextPunch, PunchType.checkIn);
      expect(record(ci: '08:00:00').nextPunch, PunchType.checkOut);
      expect(record(ci: '08:00:00', co: '12:00:00').nextPunch, PunchType.lunchEnd);
      expect(record(ci: '08:00:00', ls: '12:00:00', le: '13:00:00').nextPunch, PunchType.checkOut);
      expect(record(ci: '08:00:00', ls: '12:00:00', le: '13:00:00', co: '17:00:00').nextPunch, PunchType.checkIn);
    });

    test('workedMinutesAt conta o período em aberto e desconta o almoço', () {
      expect(record(ci: '08:00:00').workedMinutesAt(now), 120);
      expect(record(ci: '08:00:00', ls: '12:00:00').workedMinutesAt(now), 240);
      expect(record(ci: '08:00:00', ls: '12:00:00', le: '13:00:00', co: '17:30:00').workedMinutesAt(now), 510);
    });
  });

  group('MirrorDay', () {
    test('converte horas decimais em minutos e calcula o saldo', () {
      final d = day({'check_in': '07:59', 'check_out': '17:20', 'worked_hours': 8.45, 'extra_50': 0.45});
      expect(d.workedMinutes, 507);
      expect(d.balanceMinutes, 27);
      expect(d.status(now), MirrorDayStatus.positive);
    });

    test('identifica falta, folga, dia sem saída e dia em andamento', () {
      expect(day({'absence': 8.0}).status(now), MirrorDayStatus.absence);
      expect(day({'is_weekend': true, 'expected_hours': 0.0}).status(now), MirrorDayStatus.dayOff);
      expect(day({'check_in': '08:00'}).status(now), MirrorDayStatus.incomplete);
      expect(day({'date': '2026-11-03', 'check_in': '08:00'}).status(now), MirrorDayStatus.inProgress);
      expect(day({'date': '2026-11-03'}).status(now), MirrorDayStatus.inProgress);
    });
  });

  test('feriado e dia ponte sem marcações não são falta', () {
    final holiday = day({'date': '2026-11-02', 'expected_hours': 0.0, 'holiday_name': 'Finados', 'holiday_kind': 'national'});
    expect(holiday.status(now), MirrorDayStatus.holiday);
    expect(holiday.holidayLabel, 'Feriado');
    final bridge = day({'date': '2026-10-30', 'expected_hours': 0.0, 'holiday_name': 'Ponte', 'holiday_kind': 'bridge'});
    expect(bridge.isBridgeDay, isTrue);
    expect(bridge.holidayLabel, 'Dia ponte');
    final worked = day({'expected_hours': 0.0, 'holiday_name': 'Finados', 'holiday_kind': 'national', 'check_in': '08:00', 'check_out': '12:00', 'worked_hours': 4.0, 'extra_100': 4.0});
    expect(worked.status(now), MirrorDayStatus.positive);
    expect(worked.balanceMinutes, 240);
  });

  test('locais das marcações vêm da API e ignoram entradas inválidas', () {
    final day = MirrorDay.fromJson({
      'date': '2026-11-03', 'expected_hours': 8, 'worked_hours': 4, 'check_in': '08:00',
      'locations': {
        'check_in': {'latitude': -3.1019, 'longitude': -60.025, 'accuracy': 12.5},
        'check_out': {'latitude': 'x'},
      },
    });
    expect(day.locations.keys, ['check_in']);
    expect(day.locations['check_in']!.accuracy, 12.5);
    expect(day.locations['check_in']!.mapsUri.toString(), 'https://maps.google.com/?q=-3.1019%2C-60.025');
    expect(MirrorDay.fromJson({'date': '2026-11-03'}).locations, isEmpty);
  });

  test('formatBalance usa sinal e HH:MM', () {
    expect(formatBalance(27), '+00:27');
    expect(formatBalance(-83), '-01:23');
    expect(formatMinutes(467), '07:47');
  });
}
