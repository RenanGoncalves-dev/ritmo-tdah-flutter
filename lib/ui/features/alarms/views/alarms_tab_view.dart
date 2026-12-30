import 'package:material_ui/material_ui.dart';

import '../../../core/theme/ritmo_theme.dart';
import '../view_models/alarms_view_model.dart';
import 'add_alarm_sheet.dart';

/// Aba 3: Alarmes de atividades importantes com pré-aviso de transição.
class AlarmsTabView extends StatelessWidget {
  const AlarmsTabView({super.key, required this.viewModel});

  final AlarmsViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) {
        final palette = context.ritmoPalette;
        final colors = Theme.of(context).colorScheme;
        final holidayCount = viewModel.activeHolidaysInSelectedMonth;
        final holidayLabel = holidayCount == 1
            ? '1 feriado'
            : '$holidayCount feriados';

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 108),
          children: [
            Container(
              padding: const EdgeInsets.only(bottom: 8),
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: palette.hairline)),
              ),
              child: SwitchListTile(
                key: const Key('switch_pause_holidays'),
                contentPadding: EdgeInsets.zero,
                value: viewModel.globalPauseOnHolidays,
                onChanged: viewModel.setGlobalPauseOnHolidays,
                title: const Text(
                  'Pausar em feriados do mês',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                ),
                subtitle: Text(
                  !viewModel.globalPauseOnHolidays
                      ? 'Alarmes ativos tocam todos os dias'
                      : !viewModel.isAcademicCalendarEnabled
                      ? 'Calendário acadêmico desativado — alarmes seguem dias normais'
                      : '${viewModel.selectedMonthName} tem $holidayLabel em dias úteis',
                  style: TextStyle(fontSize: 12, color: palette.mutedText),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Semantics(
                    header: true,
                    child: const Text(
                      'Alarmes',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                TextButton(
                  key: const Key('btn_open_alarm_dialog'),
                  onPressed: () => showModalBottomSheet<void>(
                    context: context,
                    isScrollControlled: true,
                    builder: (_) => AddAlarmSheet(viewModel: viewModel),
                  ),
                  style: TextButton.styleFrom(
                    minimumSize: const Size(48, 48),
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                  ),
                  child: const Text(
                    '+ Novo alarme',
                    style: TextStyle(fontSize: 12),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            for (final alarm in viewModel.alarms)
              Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  border: Border(top: BorderSide(color: palette.hairline)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            alarm.formattedTime,
                            style: TextStyle(
                              fontSize: 28,
                              height: 1.1,
                              fontWeight: FontWeight.w500,
                              letterSpacing: -0.6,
                              color: alarm.enabled
                                  ? colors.onSurface
                                  : palette.mutedText,
                              fontFeatures: RitmoTheme.tabularFigures,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            alarm.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 14,
                              color: alarm.enabled
                                  ? colors.onSurface
                                  : palette.mutedText,
                            ),
                          ),
                          Text(
                            [
                              if (alarm.preAlertMinutes > 0)
                                '${alarm.preAlertMinutes} min antes',
                              if (alarm.pauseOnHolidays &&
                                  viewModel.globalPauseOnHolidays &&
                                  viewModel.isAcademicCalendarEnabled)
                                'Dias úteis'
                              else
                                'Todos os dias',
                            ].join(' · '),
                            style: TextStyle(
                              fontSize: 12,
                              color: palette.mutedText,
                            ),
                          ),
                          Wrap(
                            spacing: 4,
                            children: [
                              TextButton(
                                onPressed: () {
                                  ScaffoldMessenger.of(context)
                                    ..hideCurrentSnackBar()
                                    ..showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          alarm.preAlertMinutes > 0
                                              ? 'Em ${alarm.preAlertMinutes} min: ${alarm.title}'
                                              : 'Agora: ${alarm.title} (${alarm.formattedTime})',
                                        ),
                                      ),
                                    );
                                },
                                style: TextButton.styleFrom(
                                  minimumSize: const Size(48, 48),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                  ),
                                ),
                                child: Semantics(
                                  label: 'Testar aviso de ${alarm.title}',
                                  excludeSemantics: true,
                                  child: Text(
                                    'Testar',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: palette.mutedText,
                                      decoration: TextDecoration.underline,
                                    ),
                                  ),
                                ),
                              ),
                              if (!alarm.id.startsWith('seed-'))
                                TextButton(
                                  onPressed: () =>
                                      viewModel.removeAlarm(alarm.id),
                                  style: TextButton.styleFrom(
                                    minimumSize: const Size(48, 48),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                    ),
                                  ),
                                  child: Semantics(
                                    label: 'Remover alarme ${alarm.title}',
                                    excludeSemantics: true,
                                    child: Text(
                                      'Remover',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: colors.error,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    Semantics(
                      label:
                          'Ativar alarme ${alarm.title} às ${alarm.formattedTime}',
                      child: Switch(
                        value: alarm.enabled,
                        onChanged: (_) => viewModel.toggleAlarm(alarm.id),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}
