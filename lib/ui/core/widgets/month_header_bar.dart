import 'package:material_ui/material_ui.dart';

import '../../../domain/models/brazil_region.dart';
import '../formatters/brl_formatter.dart';
import '../state/calendar_context_view_model.dart';
import '../theme/ritmo_theme.dart';

/// Barra superior compacta: seletor mensal e base regional/escolar.
class MonthHeaderBar extends StatelessWidget {
  const MonthHeaderBar({super.key, required this.calendarContext});

  final CalendarContextViewModel calendarContext;

  @override
  Widget build(BuildContext context) {
    final palette = context.ritmoPalette;
    final colors = Theme.of(context).colorScheme;

    return ListenableBuilder(
      listenable: calendarContext,
      builder: (context, _) {
        return Container(
          decoration: BoxDecoration(
            color: palette.paper,
            border: Border(bottom: BorderSide(color: palette.hairline)),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
          child: Row(
            children: [
              IconButton(
                key: const Key('btn_prev_month'),
                tooltip: 'Mês anterior',
                onPressed: calendarContext.canStep(-1)
                    ? () => calendarContext.stepMonth(-1)
                    : null,
                icon: const Icon(Icons.chevron_left, size: 22),
              ),
              Expanded(
                flex: 3,
                child: Semantics(
                  button: true,
                  excludeSemantics: true,
                  label:
                      '${calendarContext.monthYearLabel}, tocar para escolher outro mês',
                  child: InkWell(
                    key: const Key('btn_open_month_dialog'),
                    borderRadius: BorderRadius.circular(10),
                    onTap: () => _showMonthPickerDialog(context),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 48),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Flexible(
                              child: Text(
                                calendarContext.monthYearLabel,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: -0.2,
                                  color: colors.onSurface,
                                ),
                              ),
                            ),
                            const SizedBox(width: 2),
                            Icon(
                              Icons.keyboard_arrow_down,
                              size: 18,
                              color: palette.mutedText,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              IconButton(
                key: const Key('btn_next_month'),
                tooltip: 'Próximo mês',
                onPressed: calendarContext.canStep(1)
                    ? () => calendarContext.stepMonth(1)
                    : null,
                icon: const Icon(Icons.chevron_right, size: 22),
              ),
              Flexible(
                flex: 2,
                child: Align(
                  alignment: Alignment.centerRight,
                  child: Semantics(
                    button: true,
                    excludeSemantics: true,
                    label:
                        'Base escolar: ${calendarContext.region.label}, rede ${calendarContext.network.label}. Tocar para alterar.',
                    child: TextButton(
                      key: const Key('btn_open_region_dialog'),
                      onPressed: () => _showRegionSheet(context),
                      style: TextButton.styleFrom(
                        foregroundColor: palette.mutedText,
                        minimumSize: const Size(48, 48),
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: Text(
                        calendarContext.regionNetworkLabel,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _showMonthPickerDialog(BuildContext context) {
    return showDialog<void>(
      context: context,
      builder: (_) => _MonthPickerDialog(calendarContext: calendarContext),
    );
  }

  Future<void> _showRegionSheet(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _RegionNetworkSheet(calendarContext: calendarContext),
    );
  }
}

class _MonthPickerDialog extends StatefulWidget {
  const _MonthPickerDialog({required this.calendarContext});

  final CalendarContextViewModel calendarContext;

  @override
  State<_MonthPickerDialog> createState() => _MonthPickerDialogState();
}

class _MonthPickerDialogState extends State<_MonthPickerDialog> {
  late int _pickerYear = widget.calendarContext.viewYear;

  @override
  Widget build(BuildContext context) {
    final palette = context.ritmoPalette;
    final colors = Theme.of(context).colorScheme;
    final scale = MediaQuery.textScalerOf(context).scale(1.0).clamp(1.0, 2.2);
    final years = [
      for (
        var y = widget.calendarContext.minYear;
        y <= widget.calendarContext.maxYear;
        y++
      )
        y,
    ];

    return AlertDialog(
      scrollable: true,
      titlePadding: const EdgeInsets.fromLTRB(20, 16, 12, 8),
      contentPadding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      title: Row(
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: const Text(
                'Escolher mês',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
              ),
            ),
          ),
          TextButton(
            style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Fechar'),
          ),
        ],
      ),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 320, minWidth: 260),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final year in years)
                    Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: ChoiceChip(
                        label: Text('$year'),
                        selected: year == _pickerYear,
                        onSelected: (_) => setState(() => _pickerYear = year),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: 12,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
                mainAxisExtent: 54 * scale,
              ),
              itemBuilder: (context, index) {
                final month = index + 1;
                final isSelected =
                    _pickerYear == widget.calendarContext.viewYear &&
                    month == widget.calendarContext.viewMonth;
                final holidayCount = widget.calendarContext
                    .countWeekdayHolidaysInMonth(_pickerYear, month);

                return Semantics(
                  button: true,
                  selected: isSelected,
                  excludeSemantics: true,
                  label:
                      '${BrlFormatter.monthNames[index]} $_pickerYear, $holidayCount ${holidayCount == 1 ? 'feriado' : 'feriados'}',
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () {
                      widget.calendarContext.setMonth(_pickerYear, month);
                      Navigator.of(context).pop();
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        color: isSelected ? palette.accentSoft : palette.paper,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isSelected ? colors.primary : colors.outline,
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            BrlFormatter.monthNames[index].substring(0, 3),
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: isSelected
                                  ? colors.primary
                                  : colors.onSurface,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '$holidayCount fer.',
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
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _RegionNetworkSheet extends StatelessWidget {
  const _RegionNetworkSheet({required this.calendarContext});

  final CalendarContextViewModel calendarContext;

  @override
  Widget build(BuildContext context) {
    final palette = context.ritmoPalette;
    final colors = Theme.of(context).colorScheme;

    return SafeArea(
      child: SingleChildScrollView(
        child: ListenableBuilder(
          listenable: calendarContext,
          builder: (context, _) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Semantics(
                          header: true,
                          child: const Text(
                            'Base de feriados escolares',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                      TextButton(
                        style: TextButton.styleFrom(
                          minimumSize: const Size(48, 48),
                        ),
                        onPressed: () => Navigator.of(context).pop(),
                        child: const Text('Fechar'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Região do Brasil',
                    style: TextStyle(fontSize: 12, color: palette.mutedText),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final region in BrazilRegion.values)
                        ConstrainedBox(
                          constraints: const BoxConstraints(
                            minWidth: 148,
                            maxWidth: 190,
                          ),
                          child: MergeSemantics(
                            child: Semantics(
                              button: true,
                              selected: calendarContext.region == region,
                              child: InkWell(
                                borderRadius: BorderRadius.circular(12),
                                onTap: () => calendarContext.setRegion(region),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 10,
                                  ),
                                  decoration: BoxDecoration(
                                    color: calendarContext.region == region
                                        ? palette.accentSoft
                                        : palette.paper,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: calendarContext.region == region
                                          ? colors.primary
                                          : colors.outline,
                                      width: calendarContext.region == region
                                          ? 1.5
                                          : 1,
                                    ),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        region.label,
                                        style: const TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        region.sampleCities,
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: palette.mutedText,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Text(
                    'Calendário escolar de referência',
                    style: TextStyle(fontSize: 12, color: palette.mutedText),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      for (final network in SchoolNetwork.values)
                        Expanded(
                          child: Padding(
                            padding: EdgeInsets.only(
                              right: network == SchoolNetwork.federal ? 8 : 0,
                            ),
                            child: MergeSemantics(
                              child: Semantics(
                                button: true,
                                selected: calendarContext.network == network,
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(12),
                                  onTap: () =>
                                      calendarContext.setNetwork(network),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 10,
                                    ),
                                    decoration: BoxDecoration(
                                      color: calendarContext.network == network
                                          ? palette.accentSoft
                                          : palette.paper,
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color:
                                            calendarContext.network == network
                                            ? colors.primary
                                            : colors.outline,
                                        width:
                                            calendarContext.network == network
                                            ? 1.5
                                            : 1,
                                      ),
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          network.label,
                                          style: const TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          network.description,
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: palette.mutedText,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Os feriados e pontes detectados variam mês a mês conforme a região.',
                    style: TextStyle(fontSize: 12, color: palette.mutedText),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
