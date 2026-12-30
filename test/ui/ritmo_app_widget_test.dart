import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ritmo/app.dart';
import 'package:ritmo/ui/features/calendar/views/calendar_tab_view.dart';

void main() {
  Future<void> pumpRitmo(
    WidgetTester tester, {
    Size size = const Size(430, 932),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      RitmoApp(
        today: DateTime(2026, 12, 29),
        simulatedSyncLatency: Duration.zero,
      ),
    );
    await tester.pumpAndSettle();
  }

  group('RitmoApp end-to-end flows', () {
    testWidgets('starts in non-academic Padrão mode and keeps Gastos clean', (
      tester,
    ) async {
      await pumpRitmo(tester);

      // Default is Padrão (academic OFF): Dec 29, 30, 31 = 3 working days -> 1260 / 3 = R$ 420,00
      expect(find.text('Dezembro 2026'), findsOneWidget);
      expect(find.text('Padrão'), findsOneWidget);
      expect(find.text('3 dias úteis'), findsOneWidget);
      expect(find.text('R\$ 420,00'), findsOneWidget);
      expect(find.textContaining('acadêmico'), findsNothing);
      expect(find.byKey(const Key('btn_open_calendar_tab')), findsOneWidget);
    });

    testWidgets(
      'opens dedicated Calendário tab, switches year/month, and opts into academic calendar',
      (tester) async {
        await pumpRitmo(tester);

        // Tap quiet link in Gastos to navigate straight to Calendário tab
        await tester.tap(find.byKey(const Key('btn_open_calendar_tab')));
        await tester.pumpAndSettle();

        // Check Feb 2027 (non-leap: 20 Mon-Fri) vs Feb 2028 (leap: 21 Mon-Fri)
        await tester.tap(find.byKey(const Key('calendar_year_2027')));
        await tester.pumpAndSettle();
        expect(find.text('20 úteis'), findsWidgets);

        await tester.tap(find.byKey(const Key('calendar_month_tile_2027_2')));
        await tester.pumpAndSettle();
        expect(find.text('Fevereiro 2027'), findsWidgets);
        expect(find.text('20 dias úteis'), findsOneWidget);

        await tester.tap(find.byKey(const Key('calendar_year_2028')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('calendar_month_tile_2028_2')));
        await tester.pumpAndSettle();
        expect(find.text('Fevereiro 2028'), findsWidgets);
        expect(find.text('21 dias úteis'), findsOneWidget);

        // Go back to June 2027 and optionally turn on academic calendar
        await tester.tap(find.byKey(const Key('calendar_year_2027')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('calendar_month_tile_2027_6')));
        await tester.pumpAndSettle();
        expect(find.text('22 dias úteis'), findsOneWidget);

        final calendarScrollable = find
            .descendant(
              of: find.byType(CalendarTabView),
              matching: find.byType(Scrollable),
            )
            .first;

        final academicSwitch = find.byKey(
          const Key('calendar_tab_switch_academic'),
        );
        await tester.scrollUntilVisible(
          academicSwitch,
          300,
          scrollable: calendarScrollable,
        );
        await tester.pumpAndSettle();
        await tester.tap(academicSwitch);
        await tester.pumpAndSettle();

        // Scroll to the bridge row and toggle it off -> 19 becomes 20 working days
        final bridgeRow = find.byKey(const Key('holiday_row_2027-06-25'));
        await tester.scrollUntilVisible(
          bridgeRow,
          300,
          scrollable: calendarScrollable,
        );
        await tester.pumpAndSettle();
        await tester.tap(bridgeRow);
        await tester.pumpAndSettle();

        // Return to Gastos tab and verify recalculation reflected there
        await tester.tap(find.text('Gastos'));
        await tester.pumpAndSettle();

        expect(find.text('20 dias úteis'), findsOneWidget);
        expect(find.text('R\$ 63,00'), findsOneWidget);
      },
    );

    testWidgets(
      'logs quick expense in 2 clicks and restores balance with undo',
      (tester) async {
        await pumpRitmo(tester);

        expect(find.text('R\$ 420,00'), findsOneWidget);

        // Click 1: open quick expense sheet
        await tester.tap(find.byKey(const Key('fab_quick_expense')));
        await tester.pumpAndSettle();

        // Click 2: tap first preset (Café / lanche • R$ 15) -> saves immediately & closes
        await tester.tap(find.byKey(const Key('preset_0')));
        await tester.pumpAndSettle();

        // Balance drops 1260 - 15 = 1245 -> 1245 / 3 = R$ 415,00
        expect(find.text('R\$ 415,00'), findsOneWidget);
        expect(find.text('Desfazer'), findsWidgets);

        // Undo restores exact balance and daily quota
        await tester.tap(find.text('Desfazer').first);
        await tester.pumpAndSettle();

        expect(find.text('R\$ 420,00'), findsOneWidget);
      },
    );

    testWidgets(
      'syncs simulated phone calendar without duplicates and promotes block to alarm',
      (tester) async {
        await pumpRitmo(tester);

        await tester.tap(find.text('Agenda'));
        await tester.pumpAndSettle();

        expect(find.text('Consulta odontológica'), findsNothing);

        await tester.tap(find.byKey(const Key('btn_sync_calendar')));
        await tester.pumpAndSettle();
        expect(find.text('Consulta odontológica'), findsOneWidget);

        // Second sync stays idempotent
        await tester.tap(find.byKey(const Key('btn_sync_calendar')));
        await tester.pumpAndSettle();
        expect(find.text('Consulta odontológica'), findsOneWidget);

        // Promote block to alarm in 1 tap
        await tester.tap(
          find.byKey(const Key('promote_alarm_Consulta odontológica')),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Alarmes'));
        await tester.pumpAndSettle();
        expect(find.text('Consulta odontológica'), findsOneWidget);
      },
    );

    testWidgets(
      'creates important alarm with transition pre-alert and toggles holiday pause',
      (tester) async {
        await pumpRitmo(tester);

        await tester.tap(find.text('Alarmes'));
        await tester.pumpAndSettle();

        // Default non-academic subtitle
        expect(
          find.textContaining('Calendário acadêmico desativado'),
          findsOneWidget,
        );

        await tester.tap(find.byKey(const Key('btn_open_alarm_dialog')));
        await tester.pumpAndSettle();

        await tester.enterText(
          find.byKey(const Key('input_alarm_title')),
          'Enviar relatório',
        );
        await tester.tap(find.byKey(const Key('btn_save_alarm')));
        await tester.pumpAndSettle();

        expect(find.text('Enviar relatório'), findsOneWidget);
        expect(find.textContaining('15 min antes'), findsWidgets);

        await tester.tap(find.byKey(const Key('switch_pause_holidays')));
        await tester.pumpAndSettle();
        expect(find.text('Alarmes ativos tocam todos os dias'), findsOneWidget);
      },
    );

    testWidgets('renders all 4 tabs cleanly at 360x800 compact phone width', (
      tester,
    ) async {
      await pumpRitmo(tester, size: const Size(360, 800));
      expect(tester.takeException(), isNull);

      for (final tabLabel in ['Calendário', 'Agenda', 'Alarmes', 'Gastos']) {
        await tester.tap(find.text(tabLabel));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }
    });

    testWidgets('isolates academic toggle per instance in header sheet', (
      tester,
    ) async {
      await pumpRitmo(tester);

      // Default Padrão is disabled (3 working days, R$ 420,00)
      expect(find.text('3 dias úteis'), findsOneWidget);
      expect(find.text('R\$ 420,00'), findsOneWidget);

      // Switch to optional Estudos / IF instance via top header sheet
      await tester.tap(find.byKey(const Key('btn_open_region_dialog')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('instance_chip_estudos-if')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Fechar'));
      await tester.pumpAndSettle();

      // Estudos / IF has academic enabled -> Dec 29-30 = 2 working days -> R$ 630,00
      expect(find.text('2 dias úteis'), findsOneWidget);
      expect(find.text('R\$ 630,00'), findsOneWidget);

      // Switch back to Padrão -> preserves disabled state (3 days)
      await tester.tap(find.byKey(const Key('btn_open_region_dialog')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('instance_chip_padrao')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Fechar'));
      await tester.pumpAndSettle();

      expect(find.text('3 dias úteis'), findsOneWidget);
      expect(find.text('R\$ 420,00'), findsOneWidget);
    });
  });
}
