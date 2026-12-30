import 'package:material_ui/material_ui.dart';

import '../../../domain/models/brazil_region.dart';
import '../formatters/brl_formatter.dart';
import '../state/calendar_context_view_model.dart';
import '../theme/ritmo_theme.dart';

/// Compact top header bar for month navigation and calendar instance settings.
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
                    label: calendarContext.isAcademicCalendarEnabled
                        ? 'Instância ${calendarContext.activeInstance.name}, calendário acadêmico ativo: ${calendarContext.region.label}, rede ${calendarContext.network.label}. Tocar para alterar.'
                        : 'Instância ${calendarContext.activeInstance.name}, calendário acadêmico desativado. Tocar para alterar.',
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
                final workingDays = widget.calendarContext.workingDaysInMonth(
                  _pickerYear,
                  month,
                );
                final holidayCount = widget.calendarContext
                    .countWeekdayHolidaysInMonth(_pickerYear, month);
                final showHolidays =
                    widget.calendarContext.isAcademicCalendarEnabled &&
                    holidayCount > 0;
                final utilLabel = workingDays == 1
                    ? '1 útil'
                    : '$workingDays úteis';

                return Semantics(
                  button: true,
                  selected: isSelected,
                  excludeSemantics: true,
                  label:
                      '${BrlFormatter.monthNames[index]} $_pickerYear, $utilLabel'
                      '${showHolidays ? ', $holidayCount ${holidayCount == 1 ? 'feriado' : 'feriados'}' : ''}',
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
                            showHolidays
                                ? '$utilLabel · ${holidayCount}f'
                                : utilLabel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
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

class _RegionNetworkSheet extends StatefulWidget {
  const _RegionNetworkSheet({required this.calendarContext});

  final CalendarContextViewModel calendarContext;

  @override
  State<_RegionNetworkSheet> createState() => _RegionNetworkSheetState();
}

class _RegionNetworkSheetState extends State<_RegionNetworkSheet> {
  final _newInstanceController = TextEditingController();
  final _newEventController = TextEditingController();
  bool _showNewInstanceForm = false;
  bool _newInstanceAcademic = false;
  bool _showNewEventForm = false;
  late int _selectedEventDay;

  @override
  void initState() {
    super.initState();
    final vm = widget.calendarContext;
    final lastDay = DateTime(vm.viewYear, vm.viewMonth + 1, 0).day;
    _selectedEventDay = vm.isCurrentMonth
        ? vm.today.day.clamp(1, lastDay)
        : 1.clamp(1, lastDay);
  }

  @override
  void dispose() {
    _newInstanceController.dispose();
    _newEventController.dispose();
    super.dispose();
  }

  void _createInstance() {
    final name = _newInstanceController.text.trim();
    if (name.isEmpty) return;
    widget.calendarContext.createInstance(
      name: name,
      isAcademicCalendarEnabled: _newInstanceAcademic,
    );
    setState(() {
      _newInstanceController.clear();
      _showNewInstanceForm = false;
      _newInstanceAcademic = false;
    });
  }

  void _addCustomEvent() {
    final title = _newEventController.text.trim();
    if (title.isEmpty) return;
    final vm = widget.calendarContext;
    final lastDay = DateTime(vm.viewYear, vm.viewMonth + 1, 0).day;
    final day = _selectedEventDay.clamp(1, lastDay);
    vm.addCustomAcademicEvent(
      name: title,
      startDate: DateTime(vm.viewYear, vm.viewMonth, day),
    );
    setState(() {
      _newEventController.clear();
      _showNewEventForm = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.ritmoPalette;
    final colors = Theme.of(context).colorScheme;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return SafeArea(
      child: SingleChildScrollView(
        child: ListenableBuilder(
          listenable: widget.calendarContext,
          builder: (context, _) {
            final vm = widget.calendarContext;
            final active = vm.activeInstance;
            final lastDay = DateTime(vm.viewYear, vm.viewMonth + 1, 0).day;
            final safeDay = _selectedEventDay.clamp(1, lastDay);

            return Padding(
              padding: EdgeInsets.fromLTRB(20, 16, 20, 20 + bottomInset),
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
                            'Instância e opções',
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
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Instância ativa',
                          style: TextStyle(
                            fontSize: 12,
                            color: palette.mutedText,
                          ),
                        ),
                      ),
                      TextButton(
                        key: const Key('btn_toggle_new_instance'),
                        style: TextButton.styleFrom(
                          minimumSize: const Size(48, 48),
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                        ),
                        onPressed: () => setState(
                          () => _showNewInstanceForm = !_showNewInstanceForm,
                        ),
                        child: Text(
                          _showNewInstanceForm
                              ? 'Cancelar'
                              : '+ Nova instância',
                          style: const TextStyle(fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final instance in vm.instances)
                        ChoiceChip(
                          key: Key('instance_chip_${instance.id}'),
                          label: Text(instance.name),
                          selected: instance.id == active.id,
                          onSelected: (_) => vm.selectInstance(instance.id),
                        ),
                    ],
                  ),
                  if (_showNewInstanceForm) ...[
                    const SizedBox(height: 12),
                    TextField(
                      key: const Key('input_new_instance_name'),
                      controller: _newInstanceController,
                      decoration: const InputDecoration(
                        labelText: 'Nome da instância',
                        hintText: 'Ex.: Faculdade, Freelance',
                      ),
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      value: _newInstanceAcademic,
                      onChanged: (value) =>
                          setState(() => _newInstanceAcademic = value),
                      title: const Text(
                        'Iniciar com calendário acadêmico ativo',
                        style: TextStyle(fontSize: 13),
                      ),
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: FilledButton(
                        key: const Key('btn_create_instance'),
                        onPressed: _createInstance,
                        child: const Text('Criar instância'),
                      ),
                    ),
                  ],
                  const SizedBox(height: 8),
                  Divider(color: palette.hairline),
                  SwitchListTile(
                    key: const Key('switch_academic_calendar_enabled'),
                    contentPadding: EdgeInsets.zero,
                    value: vm.isAcademicCalendarEnabled,
                    onChanged: vm.setAcademicCalendarEnabled,
                    title: const Text(
                      'Usar calendário acadêmico',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    subtitle: Text(
                      'Desconta feriados, pontes e eventos desta instância',
                      style: TextStyle(fontSize: 12, color: palette.mutedText),
                    ),
                  ),
                  if (vm.isAcademicCalendarEnabled) ...[
                    const SizedBox(height: 8),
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
                                selected: vm.region == region,
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(12),
                                  onTap: () => vm.setRegion(region),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 10,
                                    ),
                                    decoration: BoxDecoration(
                                      color: vm.region == region
                                          ? palette.accentSoft
                                          : palette.paper,
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: vm.region == region
                                            ? colors.primary
                                            : colors.outline,
                                        width: vm.region == region ? 1.5 : 1,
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
                    const SizedBox(height: 16),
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
                                  selected: vm.network == network,
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(12),
                                    onTap: () => vm.setNetwork(network),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 10,
                                      ),
                                      decoration: BoxDecoration(
                                        color: vm.network == network
                                            ? palette.accentSoft
                                            : palette.paper,
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(
                                          color: vm.network == network
                                              ? colors.primary
                                              : colors.outline,
                                          width: vm.network == network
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
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Eventos desta instância',
                            style: TextStyle(
                              fontSize: 12,
                              color: palette.mutedText,
                            ),
                          ),
                        ),
                        TextButton(
                          key: const Key('btn_toggle_new_event'),
                          style: TextButton.styleFrom(
                            minimumSize: const Size(48, 48),
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                          ),
                          onPressed: () => setState(
                            () => _showNewEventForm = !_showNewEventForm,
                          ),
                          child: Text(
                            _showNewEventForm
                                ? 'Cancelar'
                                : '+ Evento acadêmico',
                            style: const TextStyle(fontSize: 12),
                          ),
                        ),
                      ],
                    ),
                    if (_showNewEventForm) ...[
                      Row(
                        children: [
                          Expanded(
                            flex: 3,
                            child: TextField(
                              key: const Key('input_new_event_name'),
                              controller: _newEventController,
                              decoration: const InputDecoration(
                                labelText: 'Nome do evento',
                                hintText: 'Ex.: Conselho, recesso',
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            flex: 2,
                            child: DropdownButtonFormField<int>(
                              isExpanded: true,
                              initialValue: safeDay,
                              decoration: InputDecoration(
                                labelText:
                                    'Dia (${BrlFormatter.monthShort[vm.viewMonth - 1]})',
                              ),
                              items: [
                                for (var d = 1; d <= lastDay; d++)
                                  DropdownMenuItem(value: d, child: Text('$d')),
                              ],
                              onChanged: (value) {
                                if (value != null) {
                                  setState(() => _selectedEventDay = value);
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Align(
                        alignment: Alignment.centerRight,
                        child: FilledButton(
                          key: const Key('btn_save_custom_event'),
                          onPressed: _addCustomEvent,
                          child: const Text('Adicionar evento'),
                        ),
                      ),
                    ],
                    if (active.academicEvents.isNotEmpty)
                      for (final event in active.academicEvents)
                        Container(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          decoration: BoxDecoration(
                            border: Border(
                              top: BorderSide(color: palette.hairline),
                            ),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  '${event.name} · ${BrlFormatter.shortDate(event.startDate)}',
                                  style: const TextStyle(fontSize: 13),
                                ),
                              ),
                              IconButton(
                                tooltip: 'Remover ${event.name}',
                                onPressed: () =>
                                    vm.removeCustomAcademicEvent(event.id),
                                icon: Icon(
                                  Icons.close,
                                  size: 18,
                                  color: palette.mutedText,
                                ),
                              ),
                            ],
                          ),
                        ),
                  ] else ...[
                    const SizedBox(height: 6),
                    Text(
                      'Calendário acadêmico desativado para "${active.name}". Todos os dias de segunda a sexta entram como dias úteis.',
                      style: TextStyle(fontSize: 12, color: palette.mutedText),
                    ),
                  ],
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
