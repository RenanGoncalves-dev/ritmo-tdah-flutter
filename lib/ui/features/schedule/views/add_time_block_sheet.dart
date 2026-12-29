import 'package:material_ui/material_ui.dart';

import '../../../core/theme/ritmo_theme.dart';
import '../view_models/schedule_view_model.dart';

class AddTimeBlockSheet extends StatefulWidget {
  const AddTimeBlockSheet({super.key, required this.viewModel});

  final ScheduleViewModel viewModel;

  @override
  State<AddTimeBlockSheet> createState() => _AddTimeBlockSheetState();
}

class _AddTimeBlockSheetState extends State<AddTimeBlockSheet> {
  final _titleController = TextEditingController();
  final _noteController = TextEditingController();
  TimeOfDay _startTime = const TimeOfDay(hour: 10, minute: 0);
  int _durationMinutes = 60;
  bool _exportToPhone = true;
  String? _titleError;

  @override
  void dispose() {
    _titleController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _startTime,
    );
    if (picked != null) {
      setState(() => _startTime = picked);
    }
  }

  Future<void> _submit() async {
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      setState(() => _titleError = 'Informe o nome da atividade');
      return;
    }
    await widget.viewModel.addTimeBlock(
      startMinutes: _startTime.hour * 60 + _startTime.minute,
      durationMinutes: _durationMinutes,
      title: title,
      note: _noteController.text.trim(),
      exportToDeviceCalendar: _exportToPhone,
    );
    if (mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final timeStr =
        '${_startTime.hour.toString().padLeft(2, '0')}:${_startTime.minute.toString().padLeft(2, '0')}';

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
                      'Novo bloco de tempo',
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
              key: const Key('input_block_title'),
              controller: _titleController,
              onChanged: (_) {
                if (_titleError != null) setState(() => _titleError = null);
              },
              decoration: InputDecoration(
                labelText: 'Atividade',
                hintText: 'Ex.: Estudo de foco',
                errorText: _titleError,
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _noteController,
              decoration: const InputDecoration(
                labelText: 'Observação curta (opcional)',
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Semantics(
                    button: true,
                    label: 'Horário de início: $timeStr. Tocar para alterar.',
                    excludeSemantics: true,
                    child: OutlinedButton.icon(
                      onPressed: _pickTime,
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 48),
                        side: BorderSide(color: colors.outline),
                      ),
                      icon: const Icon(Icons.schedule, size: 18),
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
                    initialValue: _durationMinutes,
                    decoration: const InputDecoration(labelText: 'Duração'),
                    items: const [
                      DropdownMenuItem(value: 30, child: Text('30 min')),
                      DropdownMenuItem(value: 45, child: Text('45 min')),
                      DropdownMenuItem(value: 60, child: Text('1 hora')),
                      DropdownMenuItem(value: 90, child: Text('1h30')),
                      DropdownMenuItem(value: 120, child: Text('2 horas')),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        setState(() => _durationMinutes = value);
                      }
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              value: _exportToPhone,
              onChanged: (v) => setState(() => _exportToPhone = v ?? false),
              title: const Text(
                'Espelhar na agenda do telefone (simulado)',
                style: TextStyle(fontSize: 13),
              ),
            ),
            const SizedBox(height: 8),
            ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  key: const Key('btn_save_block'),
                  onPressed: _submit,
                  child: const Text('Adicionar bloco'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
