/// Utilitários leves de formatação pt-BR sem depender de `intl`.
abstract final class BrlFormatter {
  static const List<String> monthNames = [
    'Janeiro',
    'Fevereiro',
    'Março',
    'Abril',
    'Maio',
    'Junho',
    'Julho',
    'Agosto',
    'Setembro',
    'Outubro',
    'Novembro',
    'Dezembro',
  ];

  static const List<String> monthShort = [
    'jan',
    'fev',
    'mar',
    'abr',
    'mai',
    'jun',
    'jul',
    'ago',
    'set',
    'out',
    'nov',
    'dez',
  ];

  static const List<String> weekdayShort = [
    'Seg',
    'Ter',
    'Qua',
    'Qui',
    'Sex',
    'Sáb',
    'Dom',
  ];

  static const List<String> weekdayLetterFromSunday = [
    'D',
    'S',
    'T',
    'Q',
    'Q',
    'S',
    'S',
  ];

  /// Formata `1260.5` como `R$ 1.260,50`.
  static String currency(double value) {
    final negative = value < 0;
    final abs = value.abs();
    final parts = abs.toStringAsFixed(2).split('.');
    final intPart = parts[0];
    final decPart = parts[1];

    final buffer = StringBuffer();
    for (var i = 0; i < intPart.length; i++) {
      final fromEnd = intPart.length - i;
      buffer.write(intPart[i]);
      if (fromEnd > 1 && fromEnd % 3 == 1) {
        buffer.write('.');
      }
    }
    return '${negative ? '- ' : ''}R\$ $buffer,$decPart';
  }

  /// Formata inteiro sem centavos quando o valor é exato (ex.: `R$ 15`).
  static String currencyCompact(double value) {
    if (value == value.roundToDouble()) {
      final whole = value.round().abs().toString();
      return 'R\$ $whole';
    }
    return currency(value);
  }

  static String shortDate(DateTime date) {
    final d = date.day.toString().padLeft(2, '0');
    return '$d ${monthShort[date.month - 1]}';
  }

  static String time(DateTime date) {
    final h = date.hour.toString().padLeft(2, '0');
    final m = date.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  static String monthYear(int year, int month) =>
      '${monthNames[month - 1]} $year';

  static String relativeExpenseTime(DateTime date, DateTime today) {
    final dOnly = DateTime(date.year, date.month, date.day);
    final tOnly = DateTime(today.year, today.month, today.day);
    final diff = tOnly.difference(dOnly).inDays;
    if (diff == 0) return 'Hoje · ${time(date)}';
    if (diff == 1) return 'Ontem · ${time(date)}';
    return '${shortDate(date)} · ${time(date)}';
  }
}
