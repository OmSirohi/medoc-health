import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../common/utils/formatters.dart';
import '../../../../common/utils/validators.dart';
import '../../../../app/theme.dart';

class AddSettlementDialog extends StatefulWidget {
  final double maxAmount;
  final Function(double amount, String? remark) onSave;

  const AddSettlementDialog({
    super.key,
    required this.maxAmount,
    required this.onSave,
  });

  @override
  State<AddSettlementDialog> createState() => _AddSettlementDialogState();
}

class _AddSettlementDialogState extends State<AddSettlementDialog> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _remarkController = TextEditingController();

  @override
  void dispose() {
    _amountController.dispose();
    _remarkController.dispose();
    super.dispose();
  }

  void _save() {
    if (_formKey.currentState!.validate()) {
      widget.onSave(
        double.parse(_amountController.text),
        _remarkController.text.isEmpty ? null : _remarkController.text.trim(),
      );
      Navigator.of(context).pop();
    }
  }

  void _setFullAmount() {
    setState(() {
      _amountController.text = widget.maxAmount.toStringAsFixed(2);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: Container(
        width: 450,
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppTheme.approvedColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.check_circle_outline,
                      color: AppTheme.approvedColor,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Add Settlement',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.partiallySettledColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.info_outline,
                      size: 18,
                      color: AppTheme.partiallySettledColor,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Maximum settleable: ${Formatters.currency(widget.maxAmount)}',
                      style: const TextStyle(
                        color: AppTheme.partiallySettledColor,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _amountController,
                decoration: InputDecoration(
                  labelText: 'Settlement Amount',
                  hintText: '0.00',
                  prefixIcon: const Icon(Icons.currency_rupee),
                  suffixIcon: TextButton(
                    onPressed: _setFullAmount,
                    child: const Text('Full Amount'),
                  ),
                ),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
                ],
                validator: (v) => Validators.maxAmount(v, widget.maxAmount, 'Settlement'),
                autofocus: true,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _remarkController,
                decoration: const InputDecoration(
                  labelText: 'Remark (Optional)',
                  hintText: 'Add a note for this settlement',
                  prefixIcon: Icon(Icons.note_outlined),
                ),
                maxLines: 2,
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Cancel'),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton.icon(
                    onPressed: _save,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.approvedColor,
                    ),
                    icon: const Icon(Icons.check),
                    label: const Text('Add Settlement'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
