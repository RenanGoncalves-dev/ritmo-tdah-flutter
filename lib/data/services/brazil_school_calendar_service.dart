import '../../domain/models/brazil_region.dart';
import '../../domain/models/calendar_holiday.dart';

class _RegionalRule {
  const _RegionalRule(this.month, this.day, this.name, this.category);

  final int month;
  final int day;
  final String name;
  final HolidayCategory category;
}

/// Motor mensal de feriados, pontes escolares e recessos típicos do Brasil.
///
/// Usa como referência calendários comuns de Institutos Federais (IFs) e
/// redes municipais das cinco macro-regiões do país.
class BrazilSchoolCalendarService {
  static const Map<BrazilRegion, List<_RegionalRule>> _regionalRules = {
    BrazilRegion.nordeste: [
      _RegionalRule(3, 6, 'Data Magna (PE)', HolidayCategory.regional),
      _RegionalRule(6, 23, 'Véspera de São João', HolidayCategory.school),
      _RegionalRule(6, 24, 'São João', HolidayCategory.regional),
      _RegionalRule(7, 2, 'Independência da Bahia', HolidayCategory.regional),
      _RegionalRule(12, 8, 'N. Sra. da Conceição', HolidayCategory.municipal),
    ],
    BrazilRegion.sudeste: [
      _RegionalRule(
        1,
        25,
        'Aniversário de São Paulo',
        HolidayCategory.municipal,
      ),
      _RegionalRule(4, 23, 'São Jorge (RJ)', HolidayCategory.regional),
      _RegionalRule(
        7,
        9,
        'Rev. Constitucionalista (SP)',
        HolidayCategory.regional,
      ),
      _RegionalRule(
        12,
        8,
        'Imaculada Conceição (BH)',
        HolidayCategory.municipal,
      ),
    ],
    BrazilRegion.sul: [
      _RegionalRule(
        2,
        2,
        'N. Sra. dos Navegantes (POA)',
        HolidayCategory.municipal,
      ),
      _RegionalRule(
        9,
        8,
        'N. Sra. da Luz (Curitiba)',
        HolidayCategory.municipal,
      ),
      _RegionalRule(
        9,
        20,
        'Revolução Farroupilha (RS)',
        HolidayCategory.regional,
      ),
      _RegionalRule(12, 19, 'Emancipação do Paraná', HolidayCategory.regional),
    ],
    BrazilRegion.norte: [
      _RegionalRule(3, 19, 'São José (AP)', HolidayCategory.regional),
      _RegionalRule(8, 15, 'Adesão do Pará', HolidayCategory.regional),
      _RegionalRule(9, 5, 'Elevação do Amazonas', HolidayCategory.regional),
      _RegionalRule(10, 11, 'Segunda pós-Círio', HolidayCategory.school),
      _RegionalRule(10, 24, 'Aniversário de Manaus', HolidayCategory.municipal),
    ],
    BrazilRegion.centroOeste: [
      _RegionalRule(5, 24, 'Padroeira de Goiânia', HolidayCategory.municipal),
      _RegionalRule(
        8,
        26,
        'Aniversário de Campo Grande',
        HolidayCategory.municipal,
      ),
      _RegionalRule(11, 30, 'Dia do Evangélico (DF)', HolidayCategory.regional),
    ],
  };

  /// Algoritmo de Meeus/Jones/Butcher para calcular a Páscoa Gregoriana.
  DateTime computeEaster(int year) {
    final a = year % 19;
    final b = year ~/ 100;
    final c = year % 100;
    final d = b ~/ 4;
    final e = b % 4;
    final f = (b + 8) ~/ 25;
    final g = (b - f + 1) ~/ 3;
    final h = (19 * a + b - d - g + 15) % 30;
    final i = c ~/ 4;
    final k = c % 4;
    final l = (32 + 2 * e + 2 * i - h - k) % 7;
    final m = (a + 11 * h + 22 * l) ~/ 451;
    final month = (h + l - 7 * m + 114) ~/ 31;
    final day = ((h + l - 7 * m + 114) % 31) + 1;
    return DateTime(year, month, day);
  }

  /// Indica se a data cai em período típico de recesso/férias escolares.
  bool isSchoolRecessDay(DateTime date, SchoolNetwork network) {
    final m = date.month;
    final d = date.day;
    if (network == SchoolNetwork.federal) {
      return (m == 1 && d >= 2 && d <= 29) ||
          (m == 7 && d >= 12 && d <= 26) ||
          (m == 12 && d >= 21 && d <= 30);
    }
    return (m == 1 && d >= 2 && d <= 28) ||
        (m == 7 && d >= 14 && d <= 28) ||
        (m == 12 && d >= 22 && d <= 30);
  }

  /// Retorna apenas os feriados, datas escolares e pontes do mês informado.
  List<CalendarHoliday> getMonthHolidays({
    required int year,
    required int month,
    required BrazilRegion region,
    required SchoolNetwork network,
  }) {
    final easter = computeEaster(year);
    final byDate = <String, CalendarHoliday>{};

    void register(
      DateTime date,
      String name,
      HolidayCategory category, {
      bool isBridge = false,
    }) {
      if (date.year != year || date.month != month) return;
      final normalized = DateTime(date.year, date.month, date.day);
      final key = dateToIsoKey(normalized);
      byDate.putIfAbsent(
        key,
        () => CalendarHoliday(
          date: normalized,
          name: name,
          category: category,
          isBridge: isBridge,
        ),
      );
    }

    // Feriados nacionais fixos e vésperas escolares de fim de ano.
    register(
      DateTime(year, 1, 1),
      'Confraternização Universal',
      HolidayCategory.national,
    );
    register(DateTime(year, 4, 21), 'Tiradentes', HolidayCategory.national);
    register(DateTime(year, 5, 1), 'Dia do Trabalho', HolidayCategory.national);
    register(
      DateTime(year, 9, 7),
      'Independência do Brasil',
      HolidayCategory.national,
    );
    register(
      DateTime(year, 10, 12),
      'N. Sra. Aparecida',
      HolidayCategory.national,
    );
    register(DateTime(year, 11, 2), 'Finados', HolidayCategory.national);
    register(
      DateTime(year, 11, 15),
      'Proclamação da República',
      HolidayCategory.national,
    );
    register(
      DateTime(year, 11, 20),
      'Consciência Negra',
      HolidayCategory.national,
    );
    register(
      DateTime(year, 12, 24),
      'Véspera de Natal',
      HolidayCategory.school,
    );
    register(DateTime(year, 12, 25), 'Natal', HolidayCategory.national);
    register(
      DateTime(year, 12, 31),
      'Véspera de Ano Novo',
      HolidayCategory.school,
    );

    // Datas móveis baseadas na Páscoa.
    register(
      easter.subtract(const Duration(days: 48)),
      'Carnaval (segunda)',
      HolidayCategory.school,
    );
    register(
      easter.subtract(const Duration(days: 47)),
      'Carnaval (terça)',
      HolidayCategory.national,
    );
    register(
      easter.subtract(const Duration(days: 46)),
      'Quarta de Cinzas',
      HolidayCategory.school,
    );
    register(
      easter.subtract(const Duration(days: 2)),
      'Sexta-Feira Santa',
      HolidayCategory.national,
    );
    register(
      easter.add(const Duration(days: 60)),
      'Corpus Christi',
      HolidayCategory.school,
    );
    register(
      easter.add(const Duration(days: 61)),
      'Emenda de Corpus Christi',
      HolidayCategory.bridge,
      isBridge: true,
    );

    // Marcos escolares.
    register(
      DateTime(year, 10, 15),
      'Dia do Professor',
      HolidayCategory.school,
    );
    if (network == SchoolNetwork.federal) {
      register(
        DateTime(year, 10, 28),
        'Dia do Servidor Público',
        HolidayCategory.federal,
      );
    }

    // Feriados regionais e municipais.
    final rules = _regionalRules[region] ?? const [];
    for (final rule in rules) {
      if (network == SchoolNetwork.municipal ||
          rule.category != HolidayCategory.municipal) {
        register(
          DateTime(year, rule.month, rule.day),
          rule.name,
          rule.category,
        );
      }
    }

    // Pontes prováveis (segunda antes de terça ou sexta depois de quinta).
    final bridgeSeeds = <(DateTime, String?)>[
      (DateTime(year, 4, 21), 'Tiradentes'),
      (
        DateTime(year, 6, 24),
        region == BrazilRegion.nordeste ? 'São João' : null,
      ),
      (DateTime(year, 7, 9), region == BrazilRegion.sudeste ? '09/07' : null),
      (DateTime(year, 9, 7), 'Independência'),
      (DateTime(year, 10, 12), 'Aparecida'),
      (
        DateTime(year, 10, 28),
        network == SchoolNetwork.federal ? 'Servidor' : null,
      ),
      (DateTime(year, 11, 2), 'Finados'),
      (DateTime(year, 11, 15), 'República'),
      (DateTime(year, 11, 20), 'Consciência Negra'),
    ];
    for (final (dt, label) in bridgeSeeds) {
      if (label == null) continue;
      if (dt.weekday == DateTime.tuesday) {
        register(
          dt.subtract(const Duration(days: 1)),
          'Ponte de $label',
          HolidayCategory.bridge,
          isBridge: true,
        );
      } else if (dt.weekday == DateTime.thursday) {
        register(
          dt.add(const Duration(days: 1)),
          'Ponte de $label',
          HolidayCategory.bridge,
          isBridge: true,
        );
      }
    }

    final sorted = byDate.values.toList()
      ..sort((a, b) => a.date.compareTo(b.date));
    return sorted;
  }

  /// Calcula dias úteis, feriados ativos e recessos apenas do mês solicitado.
  MonthlyWorkdaySummary summarizeMonth({
    required int year,
    required int month,
    required int startDay,
    required BrazilRegion region,
    required SchoolNetwork network,
    Set<String> excludedHolidayKeys = const {},
    bool discountSchoolRecess = false,
  }) {
    final lastDay = DateTime(year, month + 1, 0).day;
    final clampedStart = startDay.clamp(1, lastDay);
    final holidays = getMonthHolidays(
      year: year,
      month: month,
      region: region,
      network: network,
    );
    final holidayByKey = {for (final h in holidays) h.isoKey: h};

    var totalWeekdays = 0;
    var activeHolidayWeekdays = 0;
    var availableRecessDays = 0;
    var recessDaysDiscounted = 0;
    var workingDaysRaw = 0;
    final recessKeys = <String>{};

    for (var day = clampedStart; day <= lastDay; day++) {
      final date = DateTime(year, month, day);
      final isWeekend =
          date.weekday == DateTime.saturday || date.weekday == DateTime.sunday;
      if (isWeekend) continue;

      totalWeekdays++;
      final key = dateToIsoKey(date);
      final holiday = holidayByKey[key];
      final holidayActive =
          holiday != null && !excludedHolidayKeys.contains(key);

      if (holidayActive) {
        activeHolidayWeekdays++;
        continue;
      }

      if (isSchoolRecessDay(date, network)) {
        availableRecessDays++;
        recessKeys.add(key);
        if (discountSchoolRecess) {
          recessDaysDiscounted++;
          continue;
        }
      }

      workingDaysRaw++;
    }

    return MonthlyWorkdaySummary(
      year: year,
      month: month,
      startDay: clampedStart,
      lastDay: lastDay,
      holidays: holidays,
      excludedHolidayKeys: Set<String>.unmodifiable(excludedHolidayKeys),
      totalWeekdays: totalWeekdays,
      activeHolidayWeekdays: activeHolidayWeekdays,
      availableRecessDays: availableRecessDays,
      discountRecess: discountSchoolRecess,
      recessDaysDiscounted: recessDaysDiscounted,
      workingDaysRaw: workingDaysRaw,
      recessKeys: Set<String>.unmodifiable(recessKeys),
    );
  }
}
