import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_data_provider.dart';
import '../theme/app_theme.dart';

class CreateTransactionScreen extends StatefulWidget {
  const CreateTransactionScreen({super.key});

  @override
  State<CreateTransactionScreen> createState() =>
      _CreateTransactionScreenState();
}

class _CreateTransactionScreenState extends State<CreateTransactionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _referenceController = TextEditingController();

  String _type = 'income';
  DateTime _paidAt = DateTime.now();
  int _accountId = 1;
  int _categoryId = 3;
  String _paymentMethod = 'offline-payments.cash.1';
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final data = context.read<AppDataProvider>();
      if (data.accounts.isEmpty) data.loadAccounts();
      if (data.categories.isEmpty) data.loadCategories();
    });
  }

  @override
  void dispose() {
    _amountController.dispose();
    _descriptionController.dispose();
    _referenceController.dispose();
    super.dispose();
  }

  String _formatDate(DateTime dt) =>
      '${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}/${dt.year}';

  String _formatDateForApi(DateTime dt) =>
      '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';

  String _formatDateTimeForApi(DateTime dt) =>
      '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')} ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}:${dt.second.toString().padLeft(2, '0')}';

  Future<void> _pickDate() async {
    final dt = await showDatePicker(
      context: context,
      initialDate: _paidAt,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (dt != null) setState(() => _paidAt = dt);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);

    final data = {
      'type': _type,
      'number': 'TXN-${DateTime.now().millisecondsSinceEpoch}',
      'paid_at': _formatDateTimeForApi(_paidAt),
      'amount': double.tryParse(_amountController.text) ?? 0,
      'currency_code': 'USD',
      'currency_rate': 1,
      'account_id': _accountId,
      'category_id': _categoryId,
      'description': _descriptionController.text,
      'reference': _referenceController.text,
      'payment_method': _paymentMethod,
    };

    final provider = context.read<AppDataProvider>();
    final tx = await provider.createTransaction(data);

    if (mounted) {
      setState(() => _saving = false);
      if (tx != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Transaction créée avec succès!')),
        );
        Navigator.of(context).pop();
      } else {
        final errorMsg = provider.error ?? 'Erreur lors de la création';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(errorMsg), duration: const Duration(seconds: 5)),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Nouvelle Transaction'),
        actions: [
          TextButton.icon(
            onPressed: _saving ? null : _save,
            icon: _saving
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                : const Icon(Icons.save, color: Colors.white),
            label: const Text(
              'Sauvegarder',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Type selector
            const Text(
              'Type',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: ChoiceChip(
                    label: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.arrow_downward, size: 16),
                        SizedBox(width: 4),
                        Text('Revenu'),
                      ],
                    ),
                    selected: _type == 'income',
                    selectedColor: AppTheme.successColor.withValues(alpha: 0.2),
                    onSelected: (_) => setState(() => _type = 'income'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ChoiceChip(
                    label: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.arrow_upward, size: 16),
                        SizedBox(width: 4),
                        Text('Dépense'),
                      ],
                    ),
                    selected: _type == 'expense',
                    selectedColor: AppTheme.dangerColor.withValues(alpha: 0.2),
                    onSelected: (_) => setState(() => _type = 'expense'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Amount
            TextFormField(
              controller: _amountController,
              decoration: InputDecoration(
                labelText: 'Montant',
                prefixIcon: const Icon(Icons.attach_money),
                suffixText: 'USD',
              ),
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              validator: (v) {
                if (v == null || v.isEmpty) return 'Montant requis';
                if (double.tryParse(v) == null) return 'Montant invalide';
                return null;
              },
            ),
            const SizedBox(height: 12),

            // Date
            InkWell(
              onTap: _pickDate,
              child: InputDecorator(
                decoration: const InputDecoration(
                  labelText: 'Date de paiement',
                  prefixIcon: Icon(Icons.calendar_today),
                ),
                child: Text(_formatDate(_paidAt)),
              ),
            ),
            const SizedBox(height: 12),

            // Account dropdown
            Consumer<AppDataProvider>(
              builder: (context, data, _) {
                if (data.accounts.isEmpty) {
                  return const SizedBox.shrink();
                }
                return DropdownButtonFormField<int>(
                  initialValue: data.accounts.any((a) => a.id == _accountId)
                      ? _accountId
                      : data.accounts.first.id,
                  decoration: const InputDecoration(
                    labelText: 'Compte',
                    prefixIcon: Icon(Icons.account_balance),
                  ),
                  items: data.accounts
                      .map(
                        (a) =>
                            DropdownMenuItem(value: a.id, child: Text(a.name)),
                      )
                      .toList(),
                  onChanged: (v) => setState(() => _accountId = v ?? 1),
                );
              },
            ),
            const SizedBox(height: 12),

            // Category dropdown
            Consumer<AppDataProvider>(
              builder: (context, data, _) {
                if (data.categories.isEmpty) {
                  return const SizedBox.shrink();
                }
                return DropdownButtonFormField<int>(
                  initialValue: data.categories.any((c) => c.id == _categoryId)
                      ? _categoryId
                      : data.categories.first.id,
                  decoration: const InputDecoration(
                    labelText: 'Catégorie',
                    prefixIcon: Icon(Icons.category),
                  ),
                  items: data.categories
                      .map(
                        (c) =>
                            DropdownMenuItem(value: c.id, child: Text(c.name)),
                      )
                      .toList(),
                  onChanged: (v) => setState(() => _categoryId = v ?? 1),
                );
              },
            ),
            const SizedBox(height: 12),

            // Payment method
            DropdownButtonFormField<String>(
              value: _paymentMethod,
              decoration: const InputDecoration(
                labelText: 'Mode de paiement',
                prefixIcon: Icon(Icons.payment),
              ),
              items: const [
                DropdownMenuItem(
                  value: 'offline-payments.cash.1',
                  child: Text('Espèces'),
                ),
                DropdownMenuItem(
                  value: 'offline-payments.bank_transfer.2',
                  child: Text('Virement bancaire'),
                ),
              ],
              onChanged: (v) =>
                  setState(() => _paymentMethod = v ?? _paymentMethod),
            ),
            const SizedBox(height: 12),

            // Description
            TextFormField(
              controller: _descriptionController,
              decoration: const InputDecoration(
                labelText: 'Description',
                prefixIcon: Icon(Icons.description),
              ),
              maxLines: 2,
            ),
            const SizedBox(height: 12),

            // Reference
            TextFormField(
              controller: _referenceController,
              decoration: const InputDecoration(
                labelText: 'Référence',
                prefixIcon: Icon(Icons.bookmark),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
