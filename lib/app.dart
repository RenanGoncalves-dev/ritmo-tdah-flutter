import 'package:material_ui/material_ui.dart';

import 'data/repositories/alarm_repository.dart';
import 'data/repositories/calendar_repository.dart';
import 'data/repositories/finance_repository.dart';
import 'data/repositories/schedule_repository.dart';
import 'data/services/alarm_scheduler_service.dart';
import 'data/services/brazil_school_calendar_service.dart';
import 'data/services/device_calendar_service.dart';
import 'domain/use_cases/calculate_monthly_budget_use_case.dart';
import 'ui/core/state/calendar_context_view_model.dart';
import 'ui/core/theme/ritmo_theme.dart';
import 'ui/core/widgets/adaptive_shell_scaffold.dart';
import 'ui/features/alarms/view_models/alarms_view_model.dart';
import 'ui/features/alarms/views/alarms_tab_view.dart';
import 'ui/features/calendar/views/calendar_tab_view.dart';
import 'ui/features/finance/view_models/finance_view_model.dart';
import 'ui/features/finance/views/finance_tab_view.dart';
import 'ui/features/schedule/view_models/schedule_view_model.dart';
import 'ui/features/schedule/views/schedule_tab_view.dart';

/// Raiz do aplicativo Ritmo com injeção manual de dependências (MVVM nativo).
class RitmoApp extends StatefulWidget {
  const RitmoApp({
    super.key,
    this.today,
    this.simulatedSyncLatency = const Duration(milliseconds: 450),
  });

  final DateTime? today;
  final Duration simulatedSyncLatency;

  @override
  State<RitmoApp> createState() => _RitmoAppState();
}

class _RitmoAppState extends State<RitmoApp> {
  late final CalendarContextViewModel _calendarContext;
  late final FinanceViewModel _financeViewModel;
  late final ScheduleViewModel _scheduleViewModel;
  late final AlarmsViewModel _alarmsViewModel;
  int _selectedTabIndex = 0;

  @override
  void initState() {
    super.initState();
    final refToday = widget.today ?? DateTime.now();
    final normalizedToday = DateTime(
      refToday.year,
      refToday.month,
      refToday.day,
    );
    final seedMonday = normalizedToday.subtract(
      Duration(days: normalizedToday.weekday - 1),
    );

    final calendarService = BrazilSchoolCalendarService();
    final calendarRepository = CalendarRepository(
      calendarService: calendarService,
      today: normalizedToday,
    );
    final financeRepository = FinanceRepository(seedDate: normalizedToday);
    final scheduleRepository = ScheduleRepository(
      deviceCalendarService: SimulatedDeviceCalendarService(
        simulatedLatency: widget.simulatedSyncLatency,
      ),
      seedMonday: seedMonday,
    );
    final alarmRepository = AlarmRepository(
      schedulerService: SimulatedAlarmSchedulerService(),
      calendarRepository: calendarRepository,
    );

    _calendarContext = CalendarContextViewModel(
      calendarRepository: calendarRepository,
      minYear: normalizedToday.year - 1,
      maxYear: normalizedToday.year + 2,
    );
    _financeViewModel = FinanceViewModel(
      financeRepository: financeRepository,
      calendarContext: _calendarContext,
      budgetUseCase: const CalculateMonthlyBudgetUseCase(),
    );
    _scheduleViewModel = ScheduleViewModel(
      scheduleRepository: scheduleRepository,
      calendarContext: _calendarContext,
    );
    _alarmsViewModel = AlarmsViewModel(
      alarmRepository: alarmRepository,
      calendarContext: _calendarContext,
    );
  }

  @override
  void dispose() {
    _financeViewModel.dispose();
    _scheduleViewModel.dispose();
    _alarmsViewModel.dispose();
    _calendarContext.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Ritmo',
      debugShowCheckedModeBanner: false,
      theme: RitmoTheme.light(),
      darkTheme: RitmoTheme.dark(),
      themeMode: ThemeMode.system,
      home: AdaptiveShellScaffold(
        calendarContext: _calendarContext,
        financeViewModel: _financeViewModel,
        selectedIndex: _selectedTabIndex,
        onDestinationSelected: (index) =>
            setState(() => _selectedTabIndex = index),
        tabs: [
          FinanceTabView(
            viewModel: _financeViewModel,
            calendarContext: _calendarContext,
            onOpenCalendarTab: () => setState(() => _selectedTabIndex = 1),
          ),
          CalendarTabView(calendarContext: _calendarContext),
          ScheduleTabView(
            viewModel: _scheduleViewModel,
            alarmsViewModel: _alarmsViewModel,
          ),
          AlarmsTabView(viewModel: _alarmsViewModel),
        ],
      ),
    );
  }
}
