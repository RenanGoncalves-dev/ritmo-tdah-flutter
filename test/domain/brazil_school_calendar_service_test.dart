import 'package:flutter_test/flutter_test.dart';
import 'package:ritmo/data/services/brazil_school_calendar_service.dart';
import 'package:ritmo/domain/models/brazil_region.dart';
import 'package:ritmo/domain/models/calendar_holiday.dart';

void main() {
  final service = BrazilSchoolCalendarService();

  group('BrazilSchoolCalendarService (monthly calculation)', () {
    test(
      'detects Easter-based Carnaval and Ash Wednesday in February 2027',
      () {
        final holidays = service.getMonthHolidays(
          year: 2027,
          month: 2,
          region: BrazilRegion.nordeste,
          network: SchoolNetwork.federal,
        );

        final dates = holidays.map((h) => h.isoKey).toList();
        expect(dates, containsAll(['2027-02-08', '2027-02-09', '2027-02-10']));

        final summary = service.summarizeMonth(
          year: 2027,
          month: 2,
          startDay: 1,
          region: BrazilRegion.nordeste,
          network: SchoolNetwork.federal,
        );
        expect(summary.workingDaysRaw, equals(17));
        expect(summary.activeHolidayWeekdays, equals(3));
      },
    );

    test(
      'distinguishes Federal (IFs) and Municipal networks in October 2027',
      () {
        final federal = service.getMonthHolidays(
          year: 2027,
          month: 10,
          region: BrazilRegion.nordeste,
          network: SchoolNetwork.federal,
        );
        final municipal = service.getMonthHolidays(
          year: 2027,
          month: 10,
          region: BrazilRegion.nordeste,
          network: SchoolNetwork.municipal,
        );

        expect(federal.map((h) => h.isoKey), contains('2027-10-15'));
        expect(federal.map((h) => h.isoKey), contains('2027-10-28'));
        expect(federal.map((h) => h.isoKey), contains('2027-10-29'));
        expect(municipal.map((h) => h.isoKey), contains('2027-10-15'));
        expect(municipal.map((h) => h.isoKey), isNot(contains('2027-10-28')));
        expect(municipal.map((h) => h.isoKey), isNot(contains('2027-10-29')));
      },
    );

    test('detects regional holidays for all 5 regions of Brazil', () {
      final neJune = service.getMonthHolidays(
        year: 2027,
        month: 6,
        region: BrazilRegion.nordeste,
        network: SchoolNetwork.federal,
      );
      expect(
        neJune.map((h) => h.isoKey),
        containsAll(['2027-06-23', '2027-06-24', '2027-06-25']),
      );

      final sulSept = service.getMonthHolidays(
        year: 2027,
        month: 9,
        region: BrazilRegion.sul,
        network: SchoolNetwork.municipal,
      );
      expect(
        sulSept.map((h) => h.isoKey),
        containsAll(['2027-09-06', '2027-09-07', '2027-09-08', '2027-09-20']),
      );

      final norteAug = service.getMonthHolidays(
        year: 2027,
        month: 8,
        region: BrazilRegion.norte,
        network: SchoolNetwork.federal,
      );
      expect(norteAug.map((h) => h.isoKey), contains('2027-08-15'));

      final sudesteJul = service.getMonthHolidays(
        year: 2027,
        month: 7,
        region: BrazilRegion.sudeste,
        network: SchoolNetwork.federal,
      );
      expect(sudesteJul.map((h) => h.isoKey), contains('2027-07-09'));

      final coNov = service.getMonthHolidays(
        year: 2027,
        month: 11,
        region: BrazilRegion.centroOeste,
        network: SchoolNetwork.federal,
      );
      expect(coNov.map((h) => h.isoKey), contains('2027-11-30'));
    });

    test('marks probable Tue/Thu bridge days with isBridge = true', () {
      final nov = service.getMonthHolidays(
        year: 2027,
        month: 11,
        region: BrazilRegion.nordeste,
        network: SchoolNetwork.federal,
      );
      final bridge = nov.firstWhere((h) => h.isoKey == '2027-11-01');
      expect(bridge.isBridge, isTrue);
      expect(bridge.category, equals(HolidayCategory.bridge));
    });

    test('excluding a holiday key adds +1 working day to that month', () {
      final withBridge = service.summarizeMonth(
        year: 2027,
        month: 6,
        startDay: 1,
        region: BrazilRegion.nordeste,
        network: SchoolNetwork.federal,
      );
      final withoutBridge = service.summarizeMonth(
        year: 2027,
        month: 6,
        startDay: 1,
        region: BrazilRegion.nordeste,
        network: SchoolNetwork.federal,
        excludedHolidayKeys: const {'2027-06-25'},
      );

      expect(
        withoutBridge.workingDaysRaw,
        equals(withBridge.workingDaysRaw + 1),
      );
      expect(
        withoutBridge.activeHolidayWeekdays,
        equals(withBridge.activeHolidayWeekdays - 1),
      );
    });

    test('school recess discount only affects recess months like July', () {
      final julyNormal = service.summarizeMonth(
        year: 2027,
        month: 7,
        startDay: 1,
        region: BrazilRegion.nordeste,
        network: SchoolNetwork.federal,
      );
      final julyRecess = service.summarizeMonth(
        year: 2027,
        month: 7,
        startDay: 1,
        region: BrazilRegion.nordeste,
        network: SchoolNetwork.federal,
        discountSchoolRecess: true,
      );
      expect(julyRecess.availableRecessDays, greaterThan(0));
      expect(
        julyRecess.workingDaysRaw,
        equals(julyNormal.workingDaysRaw - julyRecess.recessDaysDiscounted),
      );

      final marchRecess = service.summarizeMonth(
        year: 2027,
        month: 3,
        startDay: 1,
        region: BrazilRegion.nordeste,
        network: SchoolNetwork.federal,
        discountSchoolRecess: true,
      );
      expect(marchRecess.availableRecessDays, equals(0));
      expect(marchRecess.recessDaysDiscounted, equals(0));
    });

    test('handles December 2026 remaining from day 29 accurately', () {
      final summary = service.summarizeMonth(
        year: 2026,
        month: 12,
        startDay: 29,
        region: BrazilRegion.nordeste,
        network: SchoolNetwork.federal,
      );
      // 29 Tue (working), 30 Wed (working), 31 Thu (Véspera de Ano Novo)
      expect(summary.calendarDays, equals(3));
      expect(summary.workingDaysRaw, equals(2));
    });
  });
}
