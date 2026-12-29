import 'package:material_ui/material_ui.dart';

import '../../../core/formatters/brl_formatter.dart';
import '../../../core/theme/ritmo_theme.dart';
import '../view_models/finance_view_model.dart';

/// Painel de lançamento rápido: 1 toque no FAB + 1 toque no atalho = salvo (`< 3` cliques).
class QuickExpenseSheet extends StatefulWidget {
  const QuickExpenseSheet({super.key, required this.financeViewModel});

  final FinanceViewModel financeViewModel;

  @override
  State<QuickExpenseSheet> createState() => _QuickExpenseSheetState();
}

class _QuickExpenseSheetState extends State<QuickExpenseSheet> {
  final _amountController = TextEditingController();
  final _labelController = TextEditingController();
  String? _amountError;

  @override
  void dispose() {
    _amountController.dispose();
    _labelController.dispose();
    super.dispose();
  }

  void _submitCustom() {
    final normalized = _amountController.text.trim().replaceAll(',', '.');
    final amount = double.tryParse(normalized);
    if (amount == null || amount <= 0) {
      setState(() => _amountError = 'Informe um valor maior que zero');
      return;
    }

    widget.financeViewModel.logExpense(
      label: _labelController.text.trim().isEmpty
          ? 'Gasto avulso'
          : _labelController.text.trim(),
      category: 'Outro',
      amount: amount,
    );
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.ritmoPalette;
    final colors = Theme.of(context).colorScheme;
    final presets = widget.financeViewModel.presets;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final scale = MediaQuery.textScalerOf(context).scale(1.0).clamp(1.0, 2.0);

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
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Semantics(
                        header: true,
                        child: const Text(
                          'Novo gasto',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Toque em um atalho para registrar direto.',
                        style: TextStyle(
                          fontSize: 12,
                          color: palette.mutedText,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                TextButton(
                  style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
                  onPressed: () => Navigator.of(context).pop(false),
                  child: const Text('Fechar'),
                ),
              ],
            ),
            const SizedBox(height: 14),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: presets.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                mainAxisExtent: 76 * scale,
              ),
              itemBuilder: (context, index) {
                final preset = presets[index];
                return MergeSemantics(
                  child: Semantics(
                    button: true,
                    child: InkWell(
                      key: Key('preset_$index'),
                      borderRadius: BorderRadius.circular(14),
                      onTap: () {
                        widget.financeViewModel.logExpense(
                          label: preset.label,
                          category: preset.category,
                          amount: preset.amount,
                        );
                        Navigator.of(context).pop(true);
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: palette.paper,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: colors.outline),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              preset.label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12,
                                color: palette.mutedText,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              BrlFormatter.currencyCompact(preset.amount),
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                                color: colors.onSurface,
                                fontFeatures: RitmoTheme.tabularFigures,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 16),
            Divider(color: palette.hairline),
            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 2,
                  child: TextField(
                    key: const Key('input_custom_expense_amount'),
                    controller: _amountController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    onChanged: (_) {
                      if (_amountError != null) {
                        setState(() => _amountError = null);
                      }
                    },
                    decoration: InputDecoration(
                      labelText: 'Valor (R\$)',
                      errorText: _amountError,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  flex: 3,
                  child: TextField(
                    key: const Key('input_custom_expense_label'),
                    controller: _labelController,
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => _submitCustom(),
                    decoration: const InputDecoration(
                      labelText: 'Descrição (opcional)',
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  key: const Key('btn_save_custom_expense'),
                  onPressed: _submitCustom,
                  child: const Text('Salvar gasto'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
