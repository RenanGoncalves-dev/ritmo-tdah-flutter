# Ritmo

Código base em Flutter (arquitetura MVVM nativa com `ChangeNotifier` + `ListenableBuilder`) para um aplicativo de finanças mensais, agenda semanal e alarmes voltado a pessoas com TDAH, com interface calma e de baixo ruído visual.

## O que já está implementado

1. **Finanças mensais (`Gastos`)**
   - Saldo dividido pelos **dias úteis do mês selecionado** (ou por dias corridos, alternável na hora).
   - No mês atual, permite alternar entre *A partir de hoje* e *Mês inteiro*, sempre com trava mínima de `1` dia para evitar divisão por zero.
   - Mini-calendário mensal com **feriados nacionais, datas escolares, pontes prováveis (seg/sex) e feriados regionais/municipais** das 5 regiões do Brasil (`Federal (IFs)` e `Municipal`).
   - Ajuste manual: toque em qualquer feriado ou ponte do mês para incluir/desconsiderar, ou ative o desconto de recesso escolar nos meses de janeiro, julho e dezembro.
2. **Gasto rápido em 2 cliques (`+ Gasto`)**
   - Clique 1 abre o painel inferior com 4 atalhos prontos e campo opcional para valor personalizado.
   - Clique 2 em um atalho salva o gasto, recalcula a cota diária imediatamente e exibe a opção **Desfazer**.
3. **Agenda semanal (`Agenda`)**
   - Linha do tempo em duas colunas proporcionais à duração do bloco.
   - Faixa de 7 dias com indicador discreto nos feriados da semana e banner informativo quando o dia selecionado é feriado/ponte.
   - Sincronização idempotente simulada com o calendário do telefone e atalho de 1 toque (`Alarme`) para promover qualquer bloco a alarme com pré-aviso de 15 min.
4. **Alarmes importantes (`Alarmes`)**
   - Criador de alarmes com **pré-aviso de transição** (5, 10 ou 15 min antes para sair do hiperfoco).
   - Regra global para pausar automaticamente alarmes de rotina nos feriados do mês, preservando alarmes críticos diários (ex.: medicação).

## Estrutura MVVM

```text
lib/
├── data/
│   ├── repositories/     # CalendarRepository, FinanceRepository, ScheduleRepository, AlarmRepository
│   └── services/         # BrazilSchoolCalendarService, DeviceCalendarService (simulado), AlarmSchedulerService (simulado)
├── domain/
│   ├── models/           # BrazilRegion, SchoolNetwork, CalendarHoliday, MonthlyWorkdaySummary, Expense, TimeBlock, ImportantAlarm
│   └── use_cases/        # CalculateMonthlyBudgetUseCase
└── ui/
    ├── core/             # RitmoTheme (claro/escuro), BrlFormatter, CalendarContextViewModel, MonthHeaderBar, AdaptiveShellScaffold
    └── features/
        ├── finance/      # FinanceViewModel, FinanceTabView, QuickExpenseSheet, EditBalanceSheet
        ├── schedule/     # ScheduleViewModel, ScheduleTabView, AddTimeBlockSheet
        └── alarms/       # AlarmsViewModel, AlarmsTabView, AddAlarmSheet
```

## Onde conectar integrações nativas reais

- **Calendário do dispositivo:** implemente a interface [`DeviceCalendarService`](lib/data/services/device_calendar_service.dart) usando o plugin `device_calendar` (ou equivalente) e injete no `ScheduleRepository` em [`lib/app.dart`](lib/app.dart).
- **Alarmes e pré-avisos locais:** implemente [`AlarmSchedulerService`](lib/data/services/alarm_scheduler_service.dart) usando `alarm` ou `flutter_local_notifications` e injete no `AlarmRepository` em [`lib/app.dart`](lib/app.dart).
- **Persistência local:** substitua o armazenamento em memória de `FinanceRepository`, `CalendarRepository`, `ScheduleRepository` e `AlarmRepository` por Drift/SQLite, Isar ou `shared_preferences`.

## Comandos úteis

```bash
flutter test
dart analyze --fatal-infos
flutter build web --release
```
