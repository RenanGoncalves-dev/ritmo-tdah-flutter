import 'package:material_ui/material_ui.dart';

import '../../../core/theme/ritmo_theme.dart';
import '../view_models/finance_view_model.dart';

class EditBalanceSheet extends StatefulWidget {
  const EditBalanceSheet({super.key, required this.financeViewModel});

  final FinanceViewModel financeViewModel;

  @override
  State<EditBalanceSheet> createState() => _EditBalanceSheetState();
}

class _EditBalanceSheetState extends State<EditBalanceSheet> {
  late final TextEditingController _controller;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(
      text: widget.financeViewModel.snapshot.currentBalance.toStringAsFixed(2),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _applyDelta(double delta) {
    final parsed =
        double.tryParse(_controller.text.trim().replaceAll(',', '.')) ?? 0.0;
    final next = (parsed + delta).clamp(0.0, 9999999.0);
    setState(() {
      _errorText = null;
      _controller.text = next.toStringAsFixed(2);
    });
  }

  void _submit() {
    final value = double.tryParse(_controller.text.trim().replaceAll(',', '.'));
    if (value == null || value < 0) {
      setState(() => _errorText = 'Informe um valor igual ou maior que zero');
      return;
    }
    widget.financeViewModel.updateBalance(value);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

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
                      'Saldo do mês',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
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
            const SizedBox(height: 12),
            TextField(
              key: const Key('input_balance_amount'),
              controller: _controller,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                fontFeatures: RitmoTheme.tabularFigures,
              ),
              onChanged: (_) {
                if (_errorText != null) setState(() => _errorText = null);
              },
              decoration: InputDecoration(
                labelText: 'Valor disponível (R\$)',
                errorText: _errorText,
              ),
              onSubmitted: (_) => _submit(),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final delta in const [-100.0, 100.0, 500.0])
                  Semantics(
                    button: true,
                    label: delta < 0
                        ? 'Subtrair 100 reais'
                        : 'Adicionar ${delta.toInt()} reais',
                    excludeSemantics: true,
                    child: OutlinedButton(
                      onPressed: () => _applyDelta(delta),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(96, 48),
                        side: BorderSide(color: colors.outline),
                      ),
                      child: Text(
                        delta < 0 ? '- R\$ 100' : '+ R\$ ${delta.toInt()}',
                        style: const TextStyle(fontSize: 12),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  key: const Key('btn_save_balance'),
                  onPressed: _submit,
                  child: const Text('Atualizar saldo'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
