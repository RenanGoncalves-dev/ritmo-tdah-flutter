import 'package:material_ui/material_ui.dart';

import '../../features/finance/view_models/finance_view_model.dart';
import '../../features/finance/views/quick_expense_sheet.dart';
import '../state/calendar_context_view_model.dart';
import '../theme/ritmo_theme.dart';
import 'month_header_bar.dart';

/// Shell responsivo (`NavigationBar` em telas compactas, `NavigationRail` em largas).
class AdaptiveShellScaffold extends StatefulWidget {
  const AdaptiveShellScaffold({
    super.key,
    required this.calendarContext,
    required this.financeViewModel,
    required this.tabs,
    required this.selectedIndex,
    required this.onDestinationSelected,
  });

  final CalendarContextViewModel calendarContext;
  final FinanceViewModel financeViewModel;
  final List<Widget> tabs;
  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;

  @override
  State<AdaptiveShellScaffold> createState() => _AdaptiveShellScaffoldState();
}

class _AdaptiveShellScaffoldState extends State<AdaptiveShellScaffold> {
  static const double _wideBreakpoint = 640.0;

  Future<void> _openQuickExpenseSheet() async {
    final added = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (_) =>
          QuickExpenseSheet(financeViewModel: widget.financeViewModel),
    );
    if (added == true && mounted) {
      final latest = widget.financeViewModel.expenses.first;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            duration: const Duration(seconds: 8),
            content: Text('${latest.label} registrado'),
            action: SnackBarAction(
              label: 'Desfazer',
              onPressed: () {
                widget.financeViewModel.undoExpense(latest.id);
              },
            ),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.ritmoPalette;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth > _wideBreakpoint;

        final bodyColumn = Column(
          children: [
            MonthHeaderBar(calendarContext: widget.calendarContext),
            Expanded(
              child: IndexedStack(
                index: widget.selectedIndex,
                children: widget.tabs,
              ),
            ),
          ],
        );

        return Scaffold(
          body: SafeArea(
            child: isWide
                ? Row(
                    children: [
                      NavigationRail(
                        selectedIndex: widget.selectedIndex,
                        onDestinationSelected: widget.onDestinationSelected,
                        labelType: NavigationRailLabelType.all,
                        destinations: const [
                          NavigationRailDestination(
                            icon: Icon(Icons.credit_card_outlined),
                            selectedIcon: Icon(Icons.credit_card),
                            label: Text('Gastos'),
                          ),
                          NavigationRailDestination(
                            icon: Icon(Icons.date_range_outlined),
                            selectedIcon: Icon(Icons.date_range),
                            label: Text('Calendário'),
                          ),
                          NavigationRailDestination(
                            icon: Icon(Icons.view_agenda_outlined),
                            selectedIcon: Icon(Icons.view_agenda),
                            label: Text('Agenda'),
                          ),
                          NavigationRailDestination(
                            icon: Icon(Icons.alarm_outlined),
                            selectedIcon: Icon(Icons.alarm),
                            label: Text('Alarmes'),
                          ),
                        ],
                      ),
                      VerticalDivider(width: 1, color: palette.hairline),
                      Expanded(
                        child: Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 520),
                            child: bodyColumn,
                          ),
                        ),
                      ),
                    ],
                  )
                : bodyColumn,
          ),
          floatingActionButton: FloatingActionButton.extended(
            key: const Key('fab_quick_expense'),
            onPressed: _openQuickExpenseSheet,
            tooltip: 'Registrar gasto rápido',
            icon: const Icon(Icons.add, size: 20),
            label: const Text(
              'Gasto',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
            ),
          ),
          bottomNavigationBar: isWide
              ? null
              : DecoratedBox(
                  decoration: BoxDecoration(
                    border: Border(top: BorderSide(color: palette.hairline)),
                  ),
                  child: NavigationBar(
                    selectedIndex: widget.selectedIndex,
                    onDestinationSelected: widget.onDestinationSelected,
                    destinations: const [
                      NavigationDestination(
                        icon: Icon(Icons.credit_card_outlined),
                        selectedIcon: Icon(Icons.credit_card),
                        label: 'Gastos',
                      ),
                      NavigationDestination(
                        icon: Icon(Icons.date_range_outlined),
                        selectedIcon: Icon(Icons.date_range),
                        label: 'Calendário',
                      ),
                      NavigationDestination(
                        icon: Icon(Icons.view_agenda_outlined),
                        selectedIcon: Icon(Icons.view_agenda),
                        label: 'Agenda',
                      ),
                      NavigationDestination(
                        icon: Icon(Icons.alarm_outlined),
                        selectedIcon: Icon(Icons.alarm),
                        label: 'Alarmes',
                      ),
                    ],
                  ),
                ),
        );
      },
    );
  }
}
