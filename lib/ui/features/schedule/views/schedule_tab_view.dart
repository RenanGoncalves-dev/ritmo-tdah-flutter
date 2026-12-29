import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../domain/models/calendar_holiday.dart';
import '../../../../domain/models/time_block.dart';
import '../../../core/formatters/brl_formatter.dart';
import '../../../core/theme/ritmo_theme.dart';
import '../../alarms/view_models/alarms_view_model.dart';
import '../view_models/schedule_view_model.dart';
import 'add_time_block_sheet.dart';

/// Aba 2: Agenda semanal com blocos proporcionais de tempo e sincronia simulada.
class ScheduleTabView extends StatelessWidget {
  const ScheduleTabView({
    super.key,
    required this.viewModel,
    required this.alarmsViewModel,
  });

  final ScheduleViewModel viewModel;
  final AlarmsViewModel alarmsViewModel;

  Future<void> _handleSync(BuildContext context) async {
    final added = await viewModel.syncWithDeviceCalendar();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            added > 0
                ? '$added ${added == 1 ? 'evento trazido' : 'eventos trazidos'} da agenda do telefone'
                : 'Agenda do telefone atualizada',
          ),
        ),
      );
  }

  Future<void> _handlePromote(BuildContext context, TimeBlock block) async {
    await alarmsViewModel.promoteTimeBlock(block);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            'Alarme criado (${block.formattedStart} + aviso 15 min)',
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([viewModel, alarmsViewModel]),
      builder: (context, _) {
        final palette = context.ritmoPalette;
        final colors = Theme.of(context).colorScheme;
        final weekDates = viewModel.weekDates;
        final weekHolidays = viewModel.holidaysInWeek;
        final dayHoliday = viewModel.selectedDayHoliday;
        final blocks = viewModel.blocksForSelectedDay;
        final syncedAt = viewModel.lastSyncedAt;

        return ListView(
          padding: const EdgeInsets.fromLTRB(12, 16, 12, 108),
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            IconButton(
                              tooltip: 'Semana anterior',
                              onPressed: () => viewModel.stepWeek(-1),
                              icon: const Icon(Icons.chevron_left, size: 20),
                            ),
                            Expanded(
                              child: Semantics(
                                container: true,
                                liveRegion: true,
                                child: Text(
                                  '${BrlFormatter.shortDate(weekDates.first)} – ${BrlFormatter.shortDate(weekDates.last)}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    fontFeatures: RitmoTheme.tabularFigures,
                                  ),
                                ),
                              ),
                            ),
                            IconButton(
                              tooltip: 'Próxima semana',
                              onPressed: () => viewModel.stepWeek(1),
                              icon: const Icon(Icons.chevron_right, size: 20),
                            ),
                          ],
                        ),
                        Padding(
                          padding: const EdgeInsets.only(left: 12),
                          child: Semantics(
                            container: true,
                            liveRegion: true,
                            child: Text(
                              syncedAt == null
                                  ? 'Agenda do telefone não sincronizada'
                                  : 'Sincronizado · ${BrlFormatter.time(syncedAt)}',
                              style: TextStyle(
                                fontSize: 12,
                                color: palette.mutedText,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  TextButton.icon(
                    key: const Key('btn_sync_calendar'),
                    onPressed: viewModel.isSyncing
                        ? null
                        : () => _handleSync(context),
                    style: TextButton.styleFrom(
                      minimumSize: const Size(48, 48),
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                    ),
                    icon: viewModel.isSyncing
                        ? const SizedBox(
                            width: 14,
                            height: 14,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              semanticsLabel: 'Sincronizando agenda',
                            ),
                          )
                        : const Icon(Icons.sync, size: 16),
                    label: Text(
                      syncedAt == null ? 'Sincronizar' : 'Atualizar',
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // 7-day strip (<= 12dp side padding keeps each cell >= 48dp wide on 360dp phones)
            Container(
              padding: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: palette.hairline)),
              ),
              child: Row(
                children: [
                  for (var i = 0; i < weekDates.length; i++)
                    Expanded(
                      child: _DayChip(
                        date: weekDates[i],
                        label: BrlFormatter.weekdayShort[i],
                        selected: i == viewModel.selectedDayIndex,
                        holidayName:
                            weekHolidays[dateToIsoKey(weekDates[i])]?.name,
                        onTap: () => viewModel.selectDay(i),
                      ),
                    ),
                ],
              ),
            ),

            if (dayHoliday != null) ...[
              const SizedBox(height: 14),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: palette.accentSoft,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${dayHoliday.name} (${dayHoliday.category.label}) — alarmes de rotina pausados se ativo.',
                    style: TextStyle(fontSize: 12, color: colors.primary),
                  ),
                ),
              ),
            ],

            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(
                        'Blocos do dia',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: palette.mutedText,
                        ),
                      ),
                    ),
                  ),
                  TextButton(
                    key: const Key('btn_open_add_block'),
                    onPressed: () => showModalBottomSheet<void>(
                      context: context,
                      isScrollControlled: true,
                      builder: (_) => AddTimeBlockSheet(viewModel: viewModel),
                    ),
                    style: TextButton.styleFrom(
                      minimumSize: const Size(48, 48),
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                    ),
                    child: const Text(
                      '+ Novo bloco',
                      style: TextStyle(fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 4),

            if (blocks.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 28),
                child: Center(
                  child: Text(
                    'Dia livre. Toque em "+ Novo bloco" se quiser planejar algo.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 13, color: palette.mutedText),
                  ),
                ),
              )
            else
              for (final block in blocks)
                Padding(
                  padding: const EdgeInsets.fromLTRB(4, 0, 4, 10),
                  child: _TimelineBlockRow(
                    block: block,
                    alarmActive: alarmsViewModel.hasAlarmForTitle(block.title),
                    onPromoteToAlarm: () => _handlePromote(context, block),
                  ),
                ),
          ],
        );
      },
    );
  }
}

class _DayChip extends StatelessWidget {
  const _DayChip({
    required this.date,
    required this.label,
    required this.selected,
    required this.holidayName,
    required this.onTap,
  });

  final DateTime date;
  final String label;
  final bool selected;
  final String? holidayName;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.ritmoPalette;
    final colors = Theme.of(context).colorScheme;
    final hasHoliday = holidayName != null;

    return Semantics(
      button: true,
      selected: selected,
      excludeSemantics: true,
      label: '$label, dia ${date.day}${hasHoliday ? ', $holidayName' : ''}',
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label.substring(0, 1),
                  style: TextStyle(fontSize: 12, color: palette.mutedText),
                ),
                const SizedBox(height: 4),
                Container(
                  constraints: const BoxConstraints(
                    minWidth: 36,
                    minHeight: 36,
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: selected ? colors.primary : Colors.transparent,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  alignment: Alignment.center,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '${date.day}',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: selected
                              ? FontWeight.w600
                              : FontWeight.w500,
                          color: selected ? colors.onPrimary : colors.onSurface,
                          fontFeatures: RitmoTheme.tabularFigures,
                        ),
                      ),
                      if (hasHoliday)
                        Container(
                          width: 4,
                          height: 4,
                          margin: const EdgeInsets.only(top: 1),
                          decoration: BoxDecoration(
                            color: selected ? colors.onPrimary : colors.primary,
                            shape: BoxShape.circle,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TimelineBlockRow extends StatelessWidget {
  const _TimelineBlockRow({
    required this.block,
    required this.alarmActive,
    required this.onPromoteToAlarm,
  });

  final TimeBlock block;
  final bool alarmActive;
  final VoidCallback onPromoteToAlarm;

  @override
  Widget build(BuildContext context) {
    final palette = context.ritmoPalette;
    final colors = Theme.of(context).colorScheme;
    final minHeight = math.max(
      72.0,
      math.min(120.0, block.durationMinutes * 0.95),
    );

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 50),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    block.formattedStart,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      fontFeatures: RitmoTheme.tabularFigures,
                    ),
                  ),
                  Text(
                    block.formattedEnd,
                    style: TextStyle(
                      fontSize: 12,
                      color: palette.mutedText,
                      fontFeatures: RitmoTheme.tabularFigures,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Container(
              constraints: BoxConstraints(minHeight: minHeight),
              padding: const EdgeInsets.fromLTRB(14, 10, 8, 10),
              decoration: BoxDecoration(
                color: palette.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: palette.hairline),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: MergeSemantics(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(
                              block.title,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              if (block.source ==
                                  BlockSource.deviceCalendar) ...[
                                Icon(
                                  Icons.smartphone_outlined,
                                  size: 14,
                                  color: palette.mutedText,
                                  semanticLabel:
                                      'Sincronizado da agenda do telefone',
                                ),
                                const SizedBox(width: 4),
                              ],
                              Expanded(
                                child: Text(
                                  block.note,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: palette.mutedText,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  Semantics(
                    button: !alarmActive,
                    excludeSemantics: true,
                    label: alarmActive
                        ? 'Alarme já ativo para ${block.title}'
                        : 'Criar alarme para ${block.title} às ${block.formattedStart}',
                    child: TextButton(
                      key: Key('promote_alarm_${block.title}'),
                      onPressed: alarmActive ? null : onPromoteToAlarm,
                      style: TextButton.styleFrom(
                        minimumSize: const Size(48, 48),
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        foregroundColor: colors.primary,
                      ),
                      child: Text(
                        alarmActive ? 'Ativo' : 'Alarme',
                        style: TextStyle(
                          fontSize: 12,
                          color: alarmActive
                              ? palette.mutedText
                              : colors.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
