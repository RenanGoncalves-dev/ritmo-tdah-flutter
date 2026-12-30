import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ritmo/app.dart';

void main() {
  Future<void> pumpRitmo(WidgetTester tester) async {
    tester.view.physicalSize = const Size(430, 932);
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
    testWidgets(
      'navigates months, shows monthly holidays, and recalculates on toggle',
      (tester) async {
        await pumpRitmo(tester);

        // Default is December 2026 remaining from day 29: 2 working days -> R$ 630,00
        expect(find.text('Dezembro 2026'), findsOneWidget);
        expect(find.text('2 dias úteis'), findsOneWidget);
        expect(find.text('R\$ 630,00'), findsOneWidget);

        // Step forward 6 months to June 2027 (Nordeste IF: 23, 24, 25 Jun -> 19 working days)
        for (var i = 0; i < 6; i++) {
          await tester.tap(find.byKey(const Key('btn_next_month')));
          await tester.pumpAndSettle();
        }
        expect(find.text('Junho 2027'), findsOneWidget);
        expect(find.text('19 dias úteis'), findsOneWidget);
        expect(find.text('São João'), findsOneWidget);

        // Scroll to the bridge row and toggle it off -> becomes 20 working days
        final bridgeRow = find.byKey(const Key('holiday_row_2027-06-25'));
        await tester.ensureVisible(bridgeRow);
        await tester.pumpAndSettle();
        await tester.tap(bridgeRow);
        await tester.pumpAndSettle();

        // Scroll back to the top so lazy ListView builds the hero header again.
        await tester.drag(find.byType(ListView), const Offset(0, 600));
        await tester.pumpAndSettle();

        expect(find.text('20 dias úteis'), findsOneWidget);
        expect(find.text('R\$ 63,00'), findsOneWidget);
      },
    );

    testWidgets(
      'logs quick expense in 2 clicks and restores balance with undo',
      (tester) async {
        await pumpRitmo(tester);

        expect(find.text('R\$ 630,00'), findsOneWidget);

        // Click 1: open quick expense sheet
        await tester.tap(find.byKey(const Key('fab_quick_expense')));
        await tester.pumpAndSettle();

        // Click 2: tap first preset (Café / lanche • R$ 15) -> saves immediately & closes
        await tester.tap(find.byKey(const Key('preset_0')));
        await tester.pumpAndSettle();

        // Balance drops 1260 - 15 = 1245 -> 1245 / 2 = R$ 622,50
        expect(find.text('R\$ 622,50'), findsOneWidget);
        expect(find.text('Desfazer'), findsWidgets);

        // Undo restores exact balance and daily quota
        await tester.tap(find.text('Desfazer').first);
        await tester.pumpAndSettle();

        expect(find.text('R\$ 630,00'), findsOneWidget);
      },
    );

    testWidgets(
      'syncs simulated phone calendar without duplicates and promotes block to alarm',
      (tester) async {
        await pumpRitmo(tester);

        await tester.tap(find.text('Agenda'));
        await tester.pumpAndSettle();

        expect(find.text('Consulta odontológica'), findsNothing);

        // First sync imports events
        await tester.tap(find.byKey(const Key('btn_sync_calendar')));
        await tester.pumpAndSettle();

        expect(find.text('Consulta odontológica'), findsOneWidget);

        // Second sync stays idempotent (still 1 item)
        await tester.tap(find.byKey(const Key('btn_sync_calendar')));
        await tester.pumpAndSettle();

        expect(find.text('Consulta odontológica'), findsOneWidget);

        // Promote block to alarm in 1 tap
        await tester.tap(
          find.byKey(const Key('promote_alarm_Consulta odontológica')),
        );
        await tester.pumpAndSettle();

        // Navigate to Alarmes tab and confirm it is present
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

        // Toggle global holiday pause switch
        final sw = find.byKey(const Key('switch_pause_holidays'));
        await tester.tap(sw);
        await tester.pumpAndSettle();

        expect(find.text('Alarmes ativos tocam todos os dias'), findsOneWidget);
      },
    );

    testWidgets(
      'toggles academic calendar per instance and recalculates working days',
      (tester) async {
        await pumpRitmo(tester);

        // Estudos / IF starts with academic calendar enabled (Dec 29-30 = 2 working days -> R$ 630,00)
        expect(find.text('2 dias úteis'), findsOneWidget);
        expect(find.text('R\$ 630,00'), findsOneWidget);

        // Open instance/calendar sheet and turn off academic calendar for Estudos / IF
        await tester.tap(find.byKey(const Key('btn_open_region_dialog')));
        await tester.pumpAndSettle();

        await tester.tap(
          find.byKey(const Key('switch_academic_calendar_enabled')),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Fechar'));
        await tester.pumpAndSettle();

        // Dec 29, 30, 31 are Tue/Wed/Thu -> 3 working days -> 1260 / 3 = R$ 420,00
        expect(find.text('3 dias úteis'), findsOneWidget);
        expect(find.text('R\$ 420,00'), findsOneWidget);
        expect(
          find.textContaining('Calendário acadêmico desativado'),
          findsOneWidget,
        );

        // Inline reactivation button restores Estudos / IF academic calendar
        final enableBtn = find.byKey(const Key('btn_enable_academic_inline'));
        await tester.ensureVisible(enableBtn);
        await tester.pumpAndSettle();
        await tester.tap(enableBtn);
        await tester.pumpAndSettle();

        await tester.drag(find.byType(ListView), const Offset(0, 600));
        await tester.pumpAndSettle();
        expect(find.text('2 dias úteis'), findsOneWidget);

        // Switching to Trabalho / Pessoal instance (academic calendar disabled by default)
        await tester.tap(find.byKey(const Key('btn_open_region_dialog')));
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(const Key('instance_chip_trabalho-pessoal')),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('Fechar'));
        await tester.pumpAndSettle();

        expect(find.text('3 dias úteis'), findsOneWidget);
        expect(find.text('R\$ 420,00'), findsOneWidget);

        // Switching back to Estudos / IF preserves its enabled state
        await tester.tap(find.byKey(const Key('btn_open_region_dialog')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('instance_chip_estudos-if')));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Fechar'));
        await tester.pumpAndSettle();

        expect(find.text('2 dias úteis'), findsOneWidget);
        expect(find.text('R\$ 630,00'), findsOneWidget);
      },
    );
  });
}
