import 'package:material_ui/material_ui.dart';

import '../../../core/theme/ritmo_theme.dart';
import '../view_models/alarms_view_model.dart';

class AddAlarmSheet extends StatefulWidget {
  const AddAlarmSheet({super.key, required this.viewModel});

  final AlarmsViewModel viewModel;

  @override
  State<AddAlarmSheet> createState() => _AddAlarmSheetState();
}

class _AddAlarmSheetState extends State<AddAlarmSheet> {
  final _titleController = TextEditingController();
  TimeOfDay _time = const TimeOfDay(hour: 9, minute: 0);
  int _preAlertMinutes = 15;
  bool _pauseOnHolidays = true;
  String? _titleError;

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(context: context, initialTime: _time);
    if (picked != null) {
      setState(() => _time = picked);
    }
  }

  Future<void> _submit() async {
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      setState(() => _titleError = 'Informe o nome da atividade');
      return;
    }
    await widget.viewModel.addAlarm(
      title: title,
      hour: _time.hour,
      minute: _time.minute,
      preAlertMinutes: _preAlertMinutes,
      pauseOnHolidays: _pauseOnHolidays,
    );
    if (mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final timeStr =
        '${_time.hour.toString().padLeft(2, '0')}:${_time.minute.toString().padLeft(2, '0')}';

    return SafeArea(
      child: SingleChildScrollView(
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
                      'Novo alarme',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                TextButton(
                  style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
                  onPressed: () => Navigator.of(context).pop(false),
                  child: const Text('Fechar'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              key: const Key('input_alarm_title'),
              controller: _titleController,
              onChanged: (_) {
                if (_titleError != null) setState(() => _titleError = null);
              },
              decoration: InputDecoration(
                labelText: 'Atividade',
                hintText: 'Ex.: Medicação, sair para aula',
                errorText: _titleError,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Semantics(
                    button: true,
                    label: 'Horário do alarme: $timeStr. Tocar para alterar.',
                    excludeSemantics: true,
                    child: OutlinedButton.icon(
                      onPressed: _pickTime,
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 48),
                        side: BorderSide(color: colors.outline),
                      ),
                      icon: const Icon(Icons.alarm, size: 18),
                      label: Text(
                        timeStr,
                        style: const TextStyle(
                          fontFeatures: RitmoTheme.tabularFigures,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: DropdownButtonFormField<int>(
                    isExpanded: true,
                    initialValue: _preAlertMinutes,
                    decoration: const InputDecoration(labelText: 'Pré-aviso'),
                    items: const [
                      DropdownMenuItem(
                        value: 15,
                        child: Text(
                          '15 min antes',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      DropdownMenuItem(
                        value: 10,
                        child: Text(
                          '10 min antes',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      DropdownMenuItem(
                        value: 5,
                        child: Text(
                          '5 min antes',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      DropdownMenuItem(
                        value: 0,
                        child: Text(
                          'Sem aviso',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        setState(() => _preAlertMinutes = value);
                      }
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              value: _pauseOnHolidays,
              onChanged: (v) => setState(() => _pauseOnHolidays = v ?? true),
              title: const Text(
                'Pausar em feriados e recessos',
                style: TextStyle(fontSize: 13),
              ),
            ),
            const SizedBox(height: 8),
            ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  key: const Key('btn_save_alarm'),
                  onPressed: _submit,
                  child: const Text('Criar alarme'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
