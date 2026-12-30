import 'package:material_ui/material_ui.dart';

import '../../../../domain/models/brazil_region.dart';
import '../../../../domain/models/calendar_holiday.dart';
import '../../../core/formatters/brl_formatter.dart';
import '../../../core/state/calendar_context_view_model.dart';
import '../../../core/theme/ritmo_theme.dart';

/// Aba 2: Cálculo de dias úteis separado por mês e ano, com calendário acadêmico opcional.
class CalendarTabView extends StatefulWidget {
  const CalendarTabView({super.key, required this.calendarContext});

  final CalendarContextViewModel calendarContext;

  @override
  State<CalendarTabView> createState() => _CalendarTabViewState();
}

class _CalendarTabViewState extends State<CalendarTabView> {
  final _newInstanceController = TextEditingController();
  final _newEventController = TextEditingController();
  late int _selectedYear = widget.calendarContext.viewYear;
  late int _lastViewYear = widget.calendarContext.viewYear;
  bool _showNewInstanceForm = false;
  bool _newInstanceAcademic = false;
  bool _showNewEventForm = false;
  int _eventStartDay = 1;
  int _eventEndDay = 1;

  @override
  void initState() {
    super.initState();
    _syncEventDaysToMonth();
  }

  @override
  void dispose() {
    _newInstanceController.dispose();
    _newEventController.dispose();
    super.dispose();
  }

  void _syncEventDaysToMonth() {
    final vm = widget.calendarContext;
    final lastDay = DateTime(vm.viewYear, vm.viewMonth + 1, 0).day;
    final defaultDay = vm.isCurrentMonth ? vm.today.day.clamp(1, lastDay) : 1;
    _eventStartDay = defaultDay;
    _eventEndDay = defaultDay;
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
    final start = _eventStartDay.clamp(1, lastDay);
    final end = _eventEndDay.clamp(start, lastDay);
    vm.addCustomAcademicEvent(
      name: title,
      startDate: DateTime(vm.viewYear, vm.viewMonth, start),
      endDate: DateTime(vm.viewYear, vm.viewMonth, end),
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
    final scale = MediaQuery.textScalerOf(context).scale(1.0).clamp(1.0, 2.0);

    return ListenableBuilder(
      listenable: widget.calendarContext,
      builder: (context, _) {
        final vm = widget.calendarContext;
        if (vm.viewYear != _lastViewYear) {
          _lastViewYear = vm.viewYear;
          _selectedYear = vm.viewYear;
        }

        final years = [for (var y = vm.minYear; y <= vm.maxYear; y++) y];
        final yearSummaries = vm.summarizeYearByMonth(_selectedYear);
        final fullSummary = vm.summarizeSelectedMonth(
          scope: MonthScope.fullMonth,
        );
        final remainingSummary = vm.isCurrentMonth
            ? vm.summarizeSelectedMonth(scope: MonthScope.remainingFromToday)
            : null;
        final active = vm.activeInstance;
        final lastDay = DateTime(vm.viewYear, vm.viewMonth + 1, 0).day;
        final safeStartDay = _eventStartDay.clamp(1, lastDay);
        final safeEndDay = _eventEndDay.clamp(safeStartDay, lastDay);

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 108),
          children: [
            // 1. Year selector + 12 monthly cards (strictly separated by month and year)
            Semantics(
              header: true,
              child: const Text(
                'Dias úteis por mês',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              'Escolha o ano e toque no mês para ver a contagem',
              style: TextStyle(fontSize: 12, color: palette.mutedText),
            ),
            const SizedBox(height: 12),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final year in years)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        key: Key('calendar_year_$year'),
                        label: Text(
                          '$year',
                          style: const TextStyle(
                            fontFeatures: RitmoTheme.tabularFigures,
                          ),
                        ),
                        selected: year == _selectedYear,
                        onSelected: (_) => setState(() => _selectedYear = year),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: 12,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
                mainAxisExtent: 64 * scale,
              ),
              itemBuilder: (context, index) {
                final month = index + 1;
                final mSummary = yearSummaries[index];
                final isSelected =
                    _selectedYear == vm.viewYear && month == vm.viewMonth;
                final utilLabel = mSummary.workingDaysRaw == 1
                    ? '1 útil'
                    : '${mSummary.workingDaysRaw} úteis';
                final hasActiveHolidays =
                    mSummary.isAcademicCalendarEnabled &&
                    mSummary.activeHolidayWeekdays > 0;

                return Semantics(
                  button: true,
                  selected: isSelected,
                  excludeSemantics: true,
                  label:
                      '${BrlFormatter.monthNames[index]} $_selectedYear, $utilLabel'
                      '${hasActiveHolidays ? ', ${mSummary.activeHolidayWeekdays} ${mSummary.activeHolidayWeekdays == 1 ? 'feriado' : 'feriados'}' : ''}',
                  child: InkWell(
                    key: Key('calendar_month_tile_${_selectedYear}_$month'),
                    borderRadius: BorderRadius.circular(12),
                    onTap: () {
                      vm.setMonth(_selectedYear, month);
                      _syncEventDaysToMonth();
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? palette.accentSoft
                            : palette.surface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isSelected ? colors.primary : palette.hairline,
                          width: isSelected ? 1.4 : 1,
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            BrlFormatter.monthNames[index].substring(0, 3),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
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
                            hasActiveHolidays
                                ? '$utilLabel · ${mSummary.activeHolidayWeekdays}f'
                                : utilLabel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              color: isSelected
                                  ? colors.primary
                                  : palette.mutedText,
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

            const SizedBox(height: 20),
            Divider(color: palette.hairline),
            const SizedBox(height: 16),

            // 2. Selected month detail & clean mini-calendar
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(
                      vm.monthYearLabel,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '${fullSummary.workingDaysRaw} ${fullSummary.workingDaysRaw == 1 ? 'dia útil' : 'dias úteis'}',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: colors.primary,
                    fontFeatures: RitmoTheme.tabularFigures,
                  ),
                ),
              ],
            ),
            if (remainingSummary != null) ...[
              const SizedBox(height: 4),
              Text(
                'Restam ${remainingSummary.workingDaysRaw} ${remainingSummary.workingDaysRaw == 1 ? 'dia útil' : 'dias úteis'} a partir de hoje (${BrlFormatter.shortDate(vm.today)}).',
                style: TextStyle(fontSize: 12, color: palette.mutedText),
              ),
            ],
            const SizedBox(height: 12),
            Container(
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
                    child: _MetricItem(
                      label: 'Seg–Sex',
                      value: '${fullSummary.totalWeekdays}',
                    ),
                  ),
                  Expanded(
                    child: _MetricItem(
                      label: 'Fins de sem.',
                      value: '${fullSummary.weekendDays}',
                    ),
                  ),
                  if (fullSummary.isAcademicCalendarEnabled)
                    Expanded(
                      child: _MetricItem(
                        label: 'Descontados',
                        value:
                            '${fullSummary.activeHolidayWeekdays + fullSummary.recessDaysDiscounted}',
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            _MonthlyMiniCalendar(
              summary: fullSummary,
              today: vm.today,
              onToggleHoliday: vm.toggleHoliday,
            ),

            const SizedBox(height: 22),
            Divider(color: palette.hairline),
            const SizedBox(height: 16),

            // 3. Optional academic calendar per instance (OFF by default)
            Semantics(
              header: true,
              child: const Text(
                'Instâncias e calendário acadêmico',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
              ),
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Instância ativa',
                    style: TextStyle(fontSize: 12, color: palette.mutedText),
                  ),
                ),
                TextButton(
                  key: const Key('calendar_tab_btn_toggle_new_instance'),
                  style: TextButton.styleFrom(
                    minimumSize: const Size(48, 48),
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                  ),
                  onPressed: () => setState(
                    () => _showNewInstanceForm = !_showNewInstanceForm,
                  ),
                  child: Text(
                    _showNewInstanceForm ? 'Cancelar' : '+ Nova instância',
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
                    key: Key('calendar_instance_chip_${instance.id}'),
                    label: Text(instance.name),
                    selected: instance.id == active.id,
                    onSelected: (_) => vm.selectInstance(instance.id),
                  ),
              ],
            ),
            if (_showNewInstanceForm) ...[
              const SizedBox(height: 12),
              TextField(
                key: const Key('calendar_tab_input_new_instance_name'),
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
                  'Ativar calendário acadêmico nesta instância',
                  style: TextStyle(fontSize: 13),
                ),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: FilledButton(
                  key: const Key('calendar_tab_btn_create_instance'),
                  onPressed: _createInstance,
                  child: const Text('Criar instância'),
                ),
              ),
            ],
            const SizedBox(height: 8),
            SwitchListTile(
              key: const Key('calendar_tab_switch_academic'),
              contentPadding: EdgeInsets.zero,
              value: vm.isAcademicCalendarEnabled,
              onChanged: vm.setAcademicCalendarEnabled,
              title: const Text(
                'Calendário acadêmico (opcional)',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
              ),
              subtitle: Text(
                vm.isAcademicCalendarEnabled
                    ? 'Ativo em "${active.name}" — desconta feriados e eventos'
                    : 'Desligado — contando todos os dias de seg a sex',
                style: TextStyle(fontSize: 12, color: palette.mutedText),
              ),
            ),

            if (vm.isAcademicCalendarEnabled) ...[
              if (fullSummary.availableRecessDays > 0) ...[
                SwitchListTile(
                  key: const Key('switch_discount_recess'),
                  contentPadding: EdgeInsets.zero,
                  value: fullSummary.discountRecess,
                  onChanged: (_) => vm.toggleDiscountRecess(),
                  title: const Text(
                    'Descontar recesso escolar',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
                  ),
                  subtitle: Text(
                    'Tira ${fullSummary.availableRecessDays} ${fullSummary.availableRecessDays == 1 ? 'dia útil' : 'dias úteis'} de recesso (${vm.network.shortCode})',
                    style: TextStyle(fontSize: 12, color: palette.mutedText),
                  ),
                ),
              ],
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
                    ChoiceChip(
                      label: Text(region.label),
                      selected: vm.region == region,
                      onSelected: (_) => vm.setRegion(region),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                'Rede escolar de referência',
                style: TextStyle(fontSize: 12, color: palette.mutedText),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final network in SchoolNetwork.values)
                    ChoiceChip(
                      label: Text(network.label),
                      selected: vm.network == network,
                      onSelected: (_) => vm.setNetwork(network),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      'Feriados e pontes neste mês',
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
              if (fullSummary.holidays.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Text(
                    'Nenhum feriado ou ponte previsto em ${BrlFormatter.monthNames[vm.viewMonth - 1].toLowerCase()}.',
                    style: TextStyle(fontSize: 12, color: palette.mutedText),
                  ),
                )
              else
                for (final holiday in fullSummary.holidays)
                  _HolidayRow(
                    holiday: holiday,
                    excluded: fullSummary.excludedHolidayKeys.contains(
                      holiday.isoKey,
                    ),
                    onToggle: () => vm.toggleHoliday(holiday.isoKey),
                  ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Eventos desta instância',
                      style: TextStyle(fontSize: 12, color: palette.mutedText),
                    ),
                  ),
                  TextButton(
                    key: const Key('calendar_tab_btn_toggle_new_event'),
                    style: TextButton.styleFrom(
                      minimumSize: const Size(48, 48),
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                    ),
                    onPressed: () => setState(() {
                      _showNewEventForm = !_showNewEventForm;
                      if (_showNewEventForm) _syncEventDaysToMonth();
                    }),
                    child: Text(
                      _showNewEventForm ? 'Cancelar' : '+ Evento acadêmico',
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
                ],
              ),
              if (_showNewEventForm) ...[
                TextField(
                  key: const Key('calendar_tab_input_new_event_name'),
                  controller: _newEventController,
                  decoration: const InputDecoration(
                    labelText: 'Nome do evento',
                    hintText: 'Ex.: Conselho, recesso',
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<int>(
                        isExpanded: true,
                        initialValue: safeStartDay,
                        decoration: InputDecoration(
                          labelText:
                              'Início (${BrlFormatter.monthShort[vm.viewMonth - 1]})',
                        ),
                        items: [
                          for (var d = 1; d <= lastDay; d++)
                            DropdownMenuItem(value: d, child: Text('$d')),
                        ],
                        onChanged: (value) {
                          if (value != null) {
                            setState(() {
                              _eventStartDay = value;
                              if (_eventEndDay < value) _eventEndDay = value;
                            });
                          }
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: DropdownButtonFormField<int>(
                        isExpanded: true,
                        initialValue: safeEndDay,
                        decoration: InputDecoration(
                          labelText:
                              'Fim (${BrlFormatter.monthShort[vm.viewMonth - 1]})',
                        ),
                        items: [
                          for (var d = safeStartDay; d <= lastDay; d++)
                            DropdownMenuItem(value: d, child: Text('$d')),
                        ],
                        onChanged: (value) {
                          if (value != null) {
                            setState(() => _eventEndDay = value);
                          }
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Align(
                  alignment: Alignment.centerRight,
                  child: FilledButton(
                    key: const Key('calendar_tab_btn_save_custom_event'),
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
                      border: Border(top: BorderSide(color: palette.hairline)),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            event.isSingleDay
                                ? '${event.name} · ${BrlFormatter.shortDate(event.startDate)}'
                                : '${event.name} · ${BrlFormatter.shortDate(event.startDate)} – ${BrlFormatter.shortDate(event.endDate)}',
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
            ],
          ],
        );
      },
    );
  }
}

class _MetricItem extends StatelessWidget {
  const _MetricItem({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final palette = context.ritmoPalette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(fontSize: 12, color: palette.mutedText)),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            fontFeatures: RitmoTheme.tabularFigures,
          ),
        ),
      ],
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
    final leadingBlanks = firstDay.weekday % 7;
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
            } else if (isWeekend) {
              fg = palette.mutedText;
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
