import 'package:material_ui/material_ui.dart';

import '../../../../domain/models/calendar_holiday.dart';
import '../../../core/formatters/brl_formatter.dart';
import '../../../core/state/calendar_context_view_model.dart';
import '../../../core/theme/ritmo_theme.dart';
import '../view_models/finance_view_model.dart';
import 'edit_balance_sheet.dart';

/// Aba 1: Cota diária baseada nos dias úteis do mês selecionado e lista limpa de feriados.
class FinanceTabView extends StatelessWidget {
  const FinanceTabView({
    super.key,
    required this.viewModel,
    required this.calendarContext,
  });

  final FinanceViewModel viewModel;
  final CalendarContextViewModel calendarContext;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([viewModel, calendarContext]),
      builder: (context, _) {
        final snap = viewModel.snapshot;
        final summary = snap.summary;
        final palette = context.ritmoPalette;
        final colors = Theme.of(context).colorScheme;
        final monthLower = BrlFormatter.monthNames[summary.month - 1]
            .toLowerCase();
        final isWorking = snap.divisorMode == QuotaDivisorMode.workingDays;
        final countText = isWorking
            ? '${snap.divisorUsed} ${snap.divisorUsed == 1 ? 'dia útil' : 'dias úteis'}'
            : '${snap.divisorUsed} ${snap.divisorUsed == 1 ? 'dia corrido' : 'dias corridos'}';
        final isLowDailyBudget = snap.dailySafeToSpend < 40;

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 108),
          children: [
            // Editorial hero block
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    viewModel.isCurrentMonth
                        ? (snap.scope == MonthScope.remainingFromToday
                              ? 'A partir de hoje (${BrlFormatter.shortDate(viewModel.today)})'
                              : 'Mês inteiro de $monthLower')
                        : 'Previsão para $monthLower de ${summary.year}',
                    maxLines: 2,
                    style: TextStyle(fontSize: 12, color: palette.mutedText),
                  ),
                ),
                if (viewModel.isCurrentMonth) ...[
                  const SizedBox(width: 8),
                  TextButton(
                    key: const Key('btn_toggle_scope'),
                    onPressed: viewModel.toggleScope,
                    style: TextButton.styleFrom(
                      minimumSize: const Size(48, 48),
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                    ),
                    child: Text(
                      snap.scope == MonthScope.remainingFromToday
                          ? 'Ver mês inteiro'
                          : 'A partir de hoje',
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 4),
            Semantics(
              container: true,
              liveRegion: true,
              child: Wrap(
                crossAxisAlignment: WrapCrossAlignment.end,
                spacing: 8,
                runSpacing: 2,
                children: [
                  Text(
                    BrlFormatter.currency(snap.dailySafeToSpend),
                    style: TextStyle(
                      fontSize: 40,
                      height: 1.05,
                      letterSpacing: -1.3,
                      fontWeight: FontWeight.w600,
                      color: colors.onSurface,
                      fontFeatures: RitmoTheme.tabularFigures,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 5),
                    child: Text(
                      isWorking ? '/ dia útil' : '/ dia corrido',
                      style: TextStyle(fontSize: 14, color: palette.mutedText),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Semantics(
              label: 'Saldo restante em relação ao orçamento de referência',
              value: '${(snap.progressFraction * 100).round()}%',
              child: ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  value: snap.progressFraction,
                  minHeight: 5,
                  backgroundColor: colors.surfaceContainerHighest,
                  color: isLowDailyBudget ? palette.warning : colors.primary,
                ),
              ),
            ),
            if (isLowDailyBudget) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(
                    Icons.info_outline,
                    size: 16,
                    color: palette.warning,
                    semanticLabel: 'Atenção',
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'Cota diária apertada: priorize gastos essenciais.',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: palette.warning,
                      ),
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 8),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 0,
              children: [
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 4,
                  children: [
                    Text(
                      countText,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: colors.onSurface,
                        fontFeatures: RitmoTheme.tabularFigures,
                      ),
                    ),
                    Text(
                      '· Saldo ${BrlFormatter.currency(snap.currentBalance)}',
                      style: TextStyle(
                        fontSize: 12,
                        color: palette.mutedText,
                        fontFeatures: RitmoTheme.tabularFigures,
                      ),
                    ),
                    TextButton(
                      key: const Key('btn_open_balance_dialog'),
                      onPressed: () => showModalBottomSheet<void>(
                        context: context,
                        isScrollControlled: true,
                        builder: (_) =>
                            EditBalanceSheet(financeViewModel: viewModel),
                      ),
                      style: TextButton.styleFrom(
                        minimumSize: const Size(48, 48),
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                      ),
                      child: Semantics(
                        label: 'Editar saldo atual',
                        excludeSemantics: true,
                        child: Text(
                          'Editar',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: colors.primary,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                TextButton(
                  key: const Key('btn_toggle_divisor'),
                  onPressed: viewModel.toggleDivisorMode,
                  style: TextButton.styleFrom(
                    minimumSize: const Size(48, 48),
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                  ),
                  child: Text(
                    isWorking ? 'ver por dias corridos' : 'ver por dias úteis',
                    style: TextStyle(
                      fontSize: 12,
                      color: palette.mutedText,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Divider(color: palette.hairline),
            const SizedBox(height: 18),

            // Monthly calendar section
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(
                      'Dias úteis em $monthLower',
                      maxLines: 2,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Semantics(
                    container: true,
                    liveRegion: true,
                    child: Text(
                      !summary.isAcademicCalendarEnabled
                          ? '${summary.workingDaysRaw} úteis · sem feriados'
                          : summary.activeHolidayWeekdays > 0
                          ? '${summary.workingDaysRaw} úteis · ${summary.activeHolidayWeekdays} ${summary.activeHolidayWeekdays == 1 ? 'feriado' : 'feriados'}'
                          : '${summary.workingDaysRaw} úteis',
                      textAlign: TextAlign.right,
                      style: TextStyle(
                        fontSize: 12,
                        color: palette.mutedText,
                        fontFeatures: RitmoTheme.tabularFigures,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            _MonthlyMiniCalendar(
              summary: summary,
              today: viewModel.today,
              onToggleHoliday: calendarContext.toggleHoliday,
            ),
            if (!summary.isAcademicCalendarEnabled) ...[
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: colors.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Calendário acadêmico desativado nesta instância (contando dias úteis de seg a sex).',
                      style: TextStyle(fontSize: 12, color: palette.mutedText),
                    ),
                    const SizedBox(height: 4),
                    TextButton(
                      key: const Key('btn_enable_academic_inline'),
                      style: TextButton.styleFrom(
                        minimumSize: const Size(48, 48),
                        padding: EdgeInsets.zero,
                      ),
                      onPressed: () =>
                          calendarContext.setAcademicCalendarEnabled(true),
                      child: const Text(
                        'Ativar calendário acadêmico',
                        style: TextStyle(fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ),
            ] else ...[
              if (summary.availableRecessDays > 0) ...[
                const SizedBox(height: 10),
                SwitchListTile(
                  key: const Key('switch_discount_recess'),
                  contentPadding: EdgeInsets.zero,
                  value: summary.discountRecess,
                  onChanged: (_) => calendarContext.toggleDiscountRecess(),
                  title: const Text(
                    'Descontar recesso escolar',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
                  ),
                  subtitle: Text(
                    'Tira ${summary.availableRecessDays} ${summary.availableRecessDays == 1 ? 'dia útil' : 'dias úteis'} de recesso (${calendarContext.network.shortCode})',
                    style: TextStyle(fontSize: 12, color: palette.mutedText),
                  ),
                ),
              ],
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      'Feriados e pontes neste mês',
                      maxLines: 2,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: palette.mutedText,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'toque para ajustar',
                    style: TextStyle(fontSize: 12, color: palette.mutedText),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              if (summary.holidays.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  child: Text(
                    'Nenhum feriado nacional ou regional previsto em $monthLower.',
                    style: TextStyle(fontSize: 12, color: palette.mutedText),
                  ),
                )
              else
                for (final holiday in summary.holidays)
                  _HolidayRow(
                    holiday: holiday,
                    excluded: summary.excludedHolidayKeys.contains(
                      holiday.isoKey,
                    ),
                    onToggle: () =>
                        calendarContext.toggleHoliday(holiday.isoKey),
                  ),
            ],

            const SizedBox(height: 22),
            Divider(color: palette.hairline),
            const SizedBox(height: 18),

            // Expenses hairline list
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Semantics(
                    header: true,
                    child: const Text(
                      'Lançamentos',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                Text(
                  BrlFormatter.currency(viewModel.totalListedExpenses),
                  style: TextStyle(
                    fontSize: 12,
                    color: palette.mutedText,
                    fontFeatures: RitmoTheme.tabularFigures,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (viewModel.expenses.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Text(
                  'Nenhum gasto lançado ainda.',
                  style: TextStyle(fontSize: 12, color: palette.mutedText),
                ),
              )
            else
              for (final expense in viewModel.expenses.take(8))
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    border: Border(top: BorderSide(color: palette.hairline)),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              expense.label,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${expense.category} · ${BrlFormatter.relativeExpenseTime(expense.createdAt, viewModel.today)}',
                              style: TextStyle(
                                fontSize: 12,
                                color: palette.mutedText,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (expense.id == viewModel.lastAddedExpenseId)
                        TextButton(
                          onPressed: () => viewModel.undoExpense(expense.id),
                          style: TextButton.styleFrom(
                            minimumSize: const Size(48, 48),
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                          ),
                          child: Semantics(
                            label: 'Desfazer gasto ${expense.label}',
                            excludeSemantics: true,
                            child: const Text(
                              'Desfazer',
                              style: TextStyle(fontSize: 12),
                            ),
                          ),
                        ),
                      Text(
                        '- ${BrlFormatter.currency(expense.amount)}',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          fontFeatures: RitmoTheme.tabularFigures,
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

class _MonthlyMiniCalendar extends StatelessWidget {
  const _MonthlyMiniCalendar({
    required this.summary,
    required this.today,
    required this.onToggleHoliday,
  });

  final MonthlyWorkdaySummary summary;
  final DateTime today;
  final ValueChanged<String> onToggleHoliday;

  @override
  Widget build(BuildContext context) {
    final palette = context.ritmoPalette;
    final colors = Theme.of(context).colorScheme;
    final scale = MediaQuery.textScalerOf(context).scale(1.0).clamp(1.0, 2.0);
    final firstDay = DateTime(summary.year, summary.month, 1);
    final leadingBlanks = firstDay.weekday % 7; // Sun=0..Sat=6
    final totalCells = leadingBlanks + summary.lastDay;

    return Column(
      children: [
        ExcludeSemantics(
          child: Row(
            children: [
              for (final letter in BrlFormatter.weekdayLetterFromSunday)
                Expanded(
                  child: Center(
                    child: Text(
                      letter,
                      style: TextStyle(fontSize: 12, color: palette.mutedText),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: totalCells,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 7,
            crossAxisSpacing: 2,
            mainAxisSpacing: 2,
            mainAxisExtent: 48 * scale,
          ),
          itemBuilder: (context, index) {
            if (index < leadingBlanks) return const SizedBox.shrink();
            final day = index - leadingBlanks + 1;
            final date = DateTime(summary.year, summary.month, day);
            final isWeekend =
                date.weekday == DateTime.saturday ||
                date.weekday == DateTime.sunday;
            final holiday = summary.holidayOn(date);
            final holidayActive =
                holiday != null &&
                !isWeekend &&
                !summary.excludedHolidayKeys.contains(holiday.isoKey);
            final holidayExcluded =
                holiday != null &&
                !isWeekend &&
                summary.excludedHolidayKeys.contains(holiday.isoKey);
            final isRecess = summary.isRecessDay(date);
            final isToday =
                date.year == today.year &&
                date.month == today.month &&
                date.day == today.day;
            final isPast = day < summary.startDay;

            Color? bg;
            Border? border;
            Color fg = colors.onSurface;
            var weight = FontWeight.w400;
            TextDecoration? decoration;

            if (holidayActive) {
              bg = palette.accentSoft;
              fg = colors.primary;
              weight = FontWeight.w600;
            } else if (holidayExcluded) {
              border = Border.all(color: colors.primary, width: 1.3);
              fg = colors.primary;
              weight = FontWeight.w500;
              decoration = TextDecoration.lineThrough;
            } else if (isWeekend || isPast) {
              fg = palette.mutedText;
              if (isRecess || isPast) {
                bg = colors.surfaceContainerHighest;
              }
            } else if (isRecess) {
              bg = colors.surfaceContainerHighest;
              fg = palette.mutedText;
            }

            if (isToday) {
              border = Border.all(color: colors.onSurface, width: 1.6);
              fg = colors.onSurface;
              weight = FontWeight.w600;
            }

            final cellChild = Container(
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: bg,
                borderRadius: BorderRadius.circular(10),
                border: border,
              ),
              child: Text(
                '$day',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: weight,
                  color: fg,
                  decoration: decoration,
                  fontFeatures: RitmoTheme.tabularFigures,
                ),
              ),
            );

            final statusDesc = [
              if (isToday) 'hoje',
              if (isPast && !isToday) 'passado',
              if (isWeekend)
                'fim de semana'
              else if (holiday != null)
                '${holiday.name}, ${holidayActive ? 'descontado' : 'ignorado'}'
              else if (isRecess)
                'recesso escolar'
              else
                'dia útil',
            ].join(', ');

            if (holiday != null && !isWeekend) {
              return Semantics(
                button: true,
                toggled: holidayActive,
                excludeSemantics: true,
                label:
                    'Dia $day de ${BrlFormatter.monthNames[summary.month - 1]}, $statusDesc',
                hint: 'Toque para incluir ou ignorar este feriado',
                child: InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: () => onToggleHoliday(holiday.isoKey),
                  child: cellChild,
                ),
              );
            }

            return Semantics(
              excludeSemantics: true,
              label:
                  'Dia $day de ${BrlFormatter.monthNames[summary.month - 1]}, $statusDesc',
              child: cellChild,
            );
          },
        ),
      ],
    );
  }
}

class _HolidayRow extends StatelessWidget {
  const _HolidayRow({
    required this.holiday,
    required this.excluded,
    required this.onToggle,
  });

  final CalendarHoliday holiday;
  final bool excluded;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final palette = context.ritmoPalette;
    final colors = Theme.of(context).colorScheme;
    final active = !holiday.isWeekend && !excluded;
    final weekdayText = BrlFormatter.weekdayShort[holiday.date.weekday - 1];

    final content = Container(
      constraints: const BoxConstraints(minHeight: 48),
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: palette.hairline)),
      ),
      child: Row(
        children: [
          if (holiday.isWeekend)
            ExcludeSemantics(
              child: SizedBox(
                width: 24,
                child: Text(
                  '—',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12, color: palette.mutedText),
                ),
              ),
            )
          else
            Container(
              width: 20,
              height: 20,
              margin: const EdgeInsets.symmetric(horizontal: 2),
              decoration: BoxDecoration(
                color: active ? colors.primary : Colors.transparent,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(
                  color: active ? colors.primary : colors.outline,
                  width: 1.5,
                ),
              ),
              child: active
                  ? Icon(Icons.check, size: 14, color: colors.onPrimary)
                  : null,
            ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  holiday.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: (excluded || holiday.isWeekend)
                        ? palette.mutedText
                        : colors.onSurface,
                    decoration: excluded && !holiday.isWeekend
                        ? TextDecoration.lineThrough
                        : null,
                  ),
                ),
                Text(
                  '${BrlFormatter.shortDate(holiday.date)} · $weekdayText${holiday.isWeekend ? ' (fim de sem.)' : ''}',
                  style: TextStyle(
                    fontSize: 12,
                    color: palette.mutedText,
                    fontFeatures: RitmoTheme.tabularFigures,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            holiday.category.label,
            style: TextStyle(fontSize: 12, color: palette.mutedText),
          ),
        ],
      ),
    );

    if (holiday.isWeekend) {
      return MergeSemantics(child: content);
    }

    return Semantics(
      button: true,
      checked: active,
      excludeSemantics: true,
      label:
          '${holiday.name}, ${BrlFormatter.shortDate(holiday.date)}, $weekdayText, ${holiday.category.label}',
      child: InkWell(
        key: Key('holiday_row_${holiday.isoKey}'),
        onTap: onToggle,
        child: content,
      ),
    );
  }
}
