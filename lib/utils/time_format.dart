/// Formata minutos como HH:MM (ex.: 467 → "07:47").
String formatMinutes(int minutes) {
  final abs = minutes.abs();
  return '${(abs ~/ 60).toString().padLeft(2, '0')}:${(abs % 60).toString().padLeft(2, '0')}';
}

/// Formata um saldo com sinal (ex.: 27 → "+00:27", -13 → "-00:13").
String formatBalance(int minutes) => '${minutes < 0 ? '-' : '+'}${formatMinutes(minutes)}';

/// "HH:MM:SS" ou "HH:MM" da API → "HH:MM"; null quando ausente.
String? shortTime(String? apiTime) => apiTime == null || apiTime.length < 5 ? null : apiTime.substring(0, 5);

/// Converte "HH:MM[:SS]" em minutos desde a meia-noite.
int? minutesOfDay(String? apiTime) {
  final t = shortTime(apiTime);
  if (t == null) return null;
  final parts = t.split(':');
  return int.parse(parts[0]) * 60 + int.parse(parts[1]);
}

/// Fuso oficial das batidas: a API grava no horário de Brasília (America/Sao_Paulo,
/// UTC−3, sem horário de verão desde 2019), qualquer que seja o fuso do aparelho.
const Duration kOfficialUtcOffset = Duration(hours: -3);

/// "Agora" no horário de Brasília, para o relógio e os cálculos baterem com o que a API grava.
DateTime officialNow() {
  final t = DateTime.now().toUtc().add(kOfficialUtcOffset);
  return DateTime(t.year, t.month, t.day, t.hour, t.minute, t.second);
}
