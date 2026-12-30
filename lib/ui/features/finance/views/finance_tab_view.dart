import 'package:material_ui/material_ui.dart';

import '../../../../domain/models/calendar_holiday.dart';
import '../../../core/formatters/brl_formatter.dart';
import '../../../core/state/calendar_context_view_model.dart';
import '../../../core/theme/ritmo_theme.dart';
import '../view_models/finance_view_model.dart';
import 'edit_balance_sheet.dart';

/// Aba 1: Cota diária baseada nos dias úteis do mês selecionado e lançamentos rápidos.
class FinanceTabView extends StatelessWidget {
  const FinanceTabView({
    super.key,
    required this.viewModel,
    required this.calendarContext,
    this.onOpenCalendarTab,
  });

  final FinanceViewModel viewModel;
  final CalendarContextViewModel calendarContext;
  final VoidCallback? onOpenCalendarTab;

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
        final utilWord = summary.workingDaysRaw == 1 ? 'útil' : 'úteis';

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

            // Single-line quiet link to the dedicated Calendário tab
            const SizedBox(height: 8),
            InkWell(
              key: const Key('btn_open_calendar_tab'),
              borderRadius: BorderRadius.circular(10),
              onTap: onOpenCalendarTab,
              child: Container(
                constraints: const BoxConstraints(minHeight: 48),
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  border: Border(
                    top: BorderSide(color: palette.hairline),
                    bottom: BorderSide(color: palette.hairline),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        summary.isAcademicCalendarEnabled &&
                                summary.activeHolidayWeekdays > 0
                            ? 'Dias úteis em $monthLower · ${summary.workingDaysRaw} $utilWord · ${summary.activeHolidayWeekdays} fer.'
                            : 'Dias úteis em $monthLower · ${summary.workingDaysRaw} $utilWord',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          color: palette.mutedText,
                          fontFeatures: RitmoTheme.tabularFigures,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Calendário →',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: colors.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 22),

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
