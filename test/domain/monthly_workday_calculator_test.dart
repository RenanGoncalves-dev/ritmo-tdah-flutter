import 'package:flutter_test/flutter_test.dart';
import 'package:ritmo/domain/models/academic_calendar.dart';
import 'package:ritmo/domain/models/calendar_holiday.dart';
import 'package:ritmo/domain/utils/monthly_workday_calculator.dart';

void main() {
  group('CalendarInstance & monthly workday calculator', () {
    test(
      'returns full Mon-Fri count when isAcademicCalendarEnabled is false',
      () {
        final instance = CalendarInstance(
          id: 'trabalho',
          name: 'Trabalho',
          isAcademicCalendarEnabled: false,
          academicEvents: [
            AcademicCalendarEvent.singleDay(
              id: 'evt-1',
              date: DateTime(2027, 6, 24),
              name: 'São João',
              category: HolidayCategory.regional,
            ),
          ],
        );

        final calc = calculateInstanceMonthlyWorkdays(
          year: 2027,
          month: 6,
          instance: instance,
        );

        // June 2027 has 22 weekdays (starts Tuesday June 1, ends Wednesday June 30).
        expect(calc.totalWeekdays, equals(22));
        expect(calc.subtractedAcademicDays, equals(0));
        expect(calc.workingDays, equals(22));
        expect(calc.subtractedDateKeys, isEmpty);
        expect(
          calculateMonthlyWorkingDays(year: 2027, month: 6, instance: instance),
          equals(22),
        );
      },
    );

    test('subtracts active weekday academic events when enabled', () {
      final instance = CalendarInstance(
        id: 'estudos',
        name: 'Estudos',
        isAcademicCalendarEnabled: true,
        academicEvents: [
          AcademicCalendarEvent.singleDay(
            id: 'evt-1',
            date: DateTime(2027, 6, 24),
            name: 'São João',
            category: HolidayCategory.regional,
          ),
          AcademicCalendarEvent.singleDay(
            id: 'evt-2',
            date: DateTime(2027, 6, 25),
            name: 'Ponte de São João',
            category: HolidayCategory.bridge,
          ),
        ],
      );

      final calc = calculateInstanceMonthlyWorkdays(
        year: 2027,
        month: 6,
        instance: instance,
      );

      expect(calc.totalWeekdays, equals(22));
      expect(calc.subtractedAcademicDays, equals(2));
      expect(calc.workingDays, equals(20));
      expect(calc.subtractedDateKeys, equals({'2027-06-24', '2027-06-25'}));
    });

    test('isolates state across multiple instances on the same month', () {
      final estudos = CalendarInstance(
        id: 'estudos',
        name: 'Estudos / IF',
        isAcademicCalendarEnabled: true,
        academicEvents: [
          AcademicCalendarEvent(
            id: 'recesso-if',
            name: 'Semana acadêmica',
            startDate: DateTime(2027, 5, 10),
            endDate: DateTime(2027, 5, 14),
          ),
        ],
      );
      final trabalho = CalendarInstance(
        id: 'trabalho',
        name: 'Trabalho',
        isAcademicCalendarEnabled: false,
        academicEvents: [
          AcademicCalendarEvent.singleDay(
            id: 'ignored',
            date: DateTime(2027, 5, 10),
            name: 'Evento desativado',
          ),
        ],
      );

      // May 2027 has 21 weekdays (May 1 is Saturday).
      expect(
        calculateMonthlyWorkingDays(year: 2027, month: 5, instance: estudos),
        equals(16),
      );
      expect(
        calculateMonthlyWorkingDays(year: 2027, month: 5, instance: trabalho),
        equals(21),
      );
    });

    test(
      'handles partial intervals and normalizes time-of-day on boundaries',
      () {
        final instance = CalendarInstance(
          id: 'partial',
          name: 'Parcial',
          isAcademicCalendarEnabled: true,
          academicEvents: [
            AcademicCalendarEvent(
              id: 'boundary-evt',
              name: 'Feriado no fim do dia',
              startDate: DateTime(2027, 6, 15, 23, 59, 59, 999),
              endDate: DateTime(2027, 6, 16, 0, 0, 1),
            ),
          ],
        );

        final calc = calculateInstanceMonthlyWorkdays(
          year: 2027,
          month: 6,
          instance: instance,
          rangeStart: DateTime(2027, 6, 15, 22, 30),
          rangeEnd: DateTime(2027, 6, 18, 23, 59, 59),
        );

        // 15 Tue, 16 Wed, 17 Thu, 18 Fri -> 4 weekdays minus 15 & 16 = 2.
        expect(calc.startDay, equals(15));
        expect(calc.endDay, equals(18));
        expect(calc.calendarDays, equals(4));
        expect(calc.totalWeekdays, equals(4));
        expect(calc.workingDays, equals(2));
      },
    );

    test(
      'deduplicates overlapping and duplicate events on the same weekday',
      () {
        final instance = CalendarInstance(
          id: 'overlap',
          name: 'Sobreposição',
          isAcademicCalendarEnabled: true,
          academicEvents: [
            AcademicCalendarEvent(
              id: 'recess',
              name: 'Recesso de julho',
              startDate: DateTime(2027, 7, 12),
              endDate: DateTime(2027, 7, 16),
            ),
            AcademicCalendarEvent.singleDay(
              id: 'dup-1',
              date: DateTime(2027, 7, 14),
              name: 'Evento interno',
            ),
            AcademicCalendarEvent.singleDay(
              id: 'dup-2',
              date: DateTime(2027, 7, 14),
              name: 'Duplicata',
            ),
          ],
        );

        // July 2027 has 22 weekdays; recess covers Mon 12..Fri 16 (5 weekdays).
        final calc = calculateInstanceMonthlyWorkdays(
          year: 2027,
          month: 7,
          instance: instance,
        );
        expect(calc.subtractedAcademicDays, equals(5));
        expect(calc.workingDays, equals(17));
      },
    );

    test('ignores weekends, informational events, and excludedHolidayKeys', () {
      final instance = CalendarInstance(
        id: 'filters',
        name: 'Filtros',
        isAcademicCalendarEnabled: true,
        excludedHolidayKeys: const {'2027-06-25'},
        academicEvents: [
          AcademicCalendarEvent.singleDay(
            id: 'sat',
            date: DateTime(2027, 6, 19), // Saturday
            name: 'Sábado letivo',
          ),
          AcademicCalendarEvent.singleDay(
            id: 'sun',
            date: DateTime(2027, 6, 20), // Sunday
            name: 'Domingo',
          ),
          AcademicCalendarEvent.singleDay(
            id: 'info',
            date: DateTime(2027, 6, 22), // Tuesday
            name: 'Entrega opcional',
            isNonWorkingDay: false,
          ),
          AcademicCalendarEvent.singleDay(
            id: 'excluded',
            date: DateTime(2027, 6, 25), // Friday (excluded)
            name: 'Ponte ignorada',
          ),
          AcademicCalendarEvent.singleDay(
            id: 'valid',
            date: DateTime(2027, 6, 24), // Thursday
            name: 'São João',
          ),
        ],
      );

      final calc = calculateInstanceMonthlyWorkdays(
        year: 2027,
        month: 6,
        instance: instance,
      );
      expect(calc.subtractedAcademicDays, equals(1));
      expect(calc.subtractedDateKeys, equals({'2027-06-24'}));
      expect(calc.workingDays, equals(21));
    });

    test('clips cross-year multi-month events accurately to queried month', () {
      final instance = CalendarInstance(
        id: 'cross-year',
        name: 'Fim de ano',
        isAcademicCalendarEnabled: true,
        academicEvents: [
          AcademicCalendarEvent(
            id: 'break',
            name: 'Recesso fim de ano',
            startDate: DateTime(2026, 12, 21),
            endDate: DateTime(2027, 1, 8),
          ),
        ],
      );

      final dec = calculateInstanceMonthlyWorkdays(
        year: 2026,
        month: 12,
        instance: instance,
      );
      final jan = calculateInstanceMonthlyWorkdays(
        year: 2027,
        month: 1,
        instance: instance,
      );

      // Dec 21..31, 2026 weekdays: 21-25 (5) + 28-31 (4) = 9. Total Dec 2026 = 23 weekdays.
      expect(dec.subtractedAcademicDays, equals(9));
      expect(dec.workingDays, equals(14));

      // Jan 1..8, 2027 weekdays: Fri 1 + Mon 4..Fri 8 (5) = 6. Total Jan 2027 = 21 weekdays.
      expect(jan.subtractedAcademicDays, equals(6));
      expect(jan.workingDays, equals(15));
    });

    test('handles leap-year February 2028 vs non-leap February 2027', () {
      const instance = CalendarInstance(
        id: 'plain',
        name: 'Padrão',
        isAcademicCalendarEnabled: false,
      );

      // 2028-02-29 is Tuesday -> 21 weekdays in Feb 2028.
      final leap = calculateInstanceMonthlyWorkdays(
        year: 2028,
        month: 2,
        instance: instance,
      );
      // 2027-02 has 28 days (starts Monday) -> 20 weekdays.
      final nonLeap = calculateInstanceMonthlyWorkdays(
        year: 2027,
        month: 2,
        instance: instance,
      );

      expect(leap.endDay, equals(29));
      expect(leap.workingDays, equals(21));
      expect(nonLeap.endDay, equals(28));
      expect(nonLeap.workingDays, equals(20));
    });

    test('returns 0 when all weekdays in range are academic holidays or range is inverted/outside', () {
      final allOff = CalendarInstance(
        id: 'all-off',
        name: 'Mês inteiro recesso',
        isAcademicCalendarEnabled: true,
        academicEvents: [
          AcademicCalendarEvent(
            id: 'full',
            name: 'Férias integrais',
            startDate: DateTime(2027, 1, 1),
            endDate: DateTime(2027, 1, 31),
          ),
        ],
      );

      final zeroCalc = calculateInstanceMonthlyWorkdays(
        year: 2027,
        month: 1,
        instance: allOff,
      );
      expect(zeroCalc.workingDays, equals(0));

      final inverted = calculateInstanceMonthlyWorkdays(
        year: 2027,
        month: 6,
        instance: allOff,
        rangeStart: DateTime(2027, 6, 20),
        rangeEnd: DateTime(2027, 6, 10),
      );
      expect(inverted.workingDays, equals(0));
      expect(inverted.calendarDays, equals(0));

      final outside = calculateInstanceMonthlyWorkdays(
        year: 2027,
        month: 6,
        instance: allOff,
        rangeStart: DateTime(2027, 5, 1),
        rangeEnd: DateTime(2027, 5, 31),
      );
      expect(outside.workingDays, equals(0));
      expect(outside.calendarDays, equals(0));
    });

    test(
      'throws ArgumentError on invalid month/year or reversed event dates',
      () {
        const instance = CalendarInstance(id: 'valid', name: 'Válida');

        expect(
          () => calculateInstanceMonthlyWorkdays(
            year: 2027,
            month: 0,
            instance: instance,
          ),
          throwsArgumentError,
        );
        expect(
          () => calculateInstanceMonthlyWorkdays(
            year: 2027,
            month: 13,
            instance: instance,
          ),
          throwsArgumentError,
        );
        expect(
          () => calculateInstanceMonthlyWorkdays(
            year: 0,
            month: 6,
            instance: instance,
          ),
          throwsArgumentError,
        );
        expect(
          () => AcademicCalendarEvent(
            id: 'bad',
            name: 'Inválido',
            startDate: DateTime(2027, 6, 10),
            endDate: DateTime(2027, 6, 9),
          ),
          throwsArgumentError,
        );
      },
    );

    test(
      'calculateInstanceYearByMonth returns 12 independent monthly results',
      () {
        const plain = CalendarInstance(
          id: 'padrao',
          name: 'Padrão',
          isAcademicCalendarEnabled: false,
        );

        final year2027 = calculateInstanceYearByMonth(
          year: 2027,
          instance: plain,
        );
        final year2028 = calculateInstanceYearByMonth(
          year: 2028,
          instance: plain,
        );

        expect(year2027.length, equals(12));
        expect(year2028.length, equals(12));
        // Feb 2027 (non-leap): 20 Mon-Fri; Feb 2028 (leap): 21 Mon-Fri.
        expect(year2027[1].month, equals(2));
        expect(year2027[1].workingDays, equals(20));
        expect(year2027[1].weekendDays, equals(8));
        expect(year2028[1].month, equals(2));
        expect(year2028[1].workingDays, equals(21));
        expect(year2028[1].weekendDays, equals(8));

        // Academic enabled per instance subtracts generated events per month.
        final academic = CalendarInstance(
          id: 'estudos',
          name: 'Estudos',
          isAcademicCalendarEnabled: true,
        );
        final academic2027 = calculateInstanceYearByMonth(
          year: 2027,
          instance: academic,
          generatedEventsForMonth: (year, month) => month == 6
              ? [
                  AcademicCalendarEvent.singleDay(
                    id: 'sj',
                    date: DateTime(year, 6, 24),
                    name: 'São João',
                  ),
                ]
              : const [],
        );
        expect(academic2027[5].subtractedAcademicDays, equals(1));
        expect(
          academic2027[5].workingDays,
          equals(year2027[5].workingDays - 1),
        );
        expect(academic2027[0].subtractedAcademicDays, equals(0));

        expect(
          () => calculateInstanceYearByMonth(year: 0, instance: plain),
          throwsArgumentError,
        );
      },
    );
  });
}
