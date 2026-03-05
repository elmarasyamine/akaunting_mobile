import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_data_provider.dart';
import '../theme/app_theme.dart';

class CreateInvoiceScreen extends StatefulWidget {
  const CreateInvoiceScreen({super.key});

  @override
  State<CreateInvoiceScreen> createState() => _CreateInvoiceScreenState();
}

class _CreateInvoiceScreenState extends State<CreateInvoiceScreen> {
  final _formKey = GlobalKey<FormState>();
  final _documentNumberController = TextEditingController();
  final _contactNameController = TextEditingController();
  final _contactEmailController = TextEditingController();
  final _notesController = TextEditingController();

  DateTime _issuedAt = DateTime.now();
  DateTime _dueAt = DateTime.now().add(const Duration(days: 30));

  final List<_InvoiceItemEntry> _items = [_InvoiceItemEntry()];
  bool _saving = false;

  @override
  void dispose() {
    _documentNumberController.dispose();
    _contactNameController.dispose();
    _contactEmailController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  double get _subtotal => _items.fold(0.0, (sum, item) => sum + item.total);

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_items.isEmpty || _items.every((i) => i.name.isEmpty)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ajoutez au moins un article')),
      );
      return;
    }

    // Validate that all items have a price > 0
    final invalidItems = _items
        .where((i) => i.name.isNotEmpty && i.price <= 0)
        .toList();
    if (invalidItems.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Le prix de chaque article doit être supérieur à 0'),
        ),
      );
      return;
    }

    setState(() => _saving = true);

    final data = {
      'type': 'invoice',
      'document_number': _documentNumberController.text,
      'status': 'draft',
      'issued_at': _formatDateTimeForApi(_issuedAt),
      'due_at': _formatDateTimeForApi(_dueAt),
      'amount': _subtotal,
      'currency_code': 'USD',
      'currency_rate': 1,
      'category_id': 3,
      'contact_id': 0,
      'contact_name': _contactNameController.text,
      'contact_email': _contactEmailController.text,
      'notes': _notesController.text,
      'items': _items
          .where((i) => i.name.isNotEmpty)
          .map(
            (i) => {
              'name': i.name,
              'description': i.description,
              'quantity': i.quantity.toStringAsFixed(2),
              'price': i.price.toStringAsFixed(2),
              'currency': 'USD',
            },
          )
          .toList(),
    };

    final provider = context.read<AppDataProvider>();
    final doc = await provider.createInvoice(data);

    if (mounted) {
      setState(() => _saving = false);
      if (doc != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Facture créée avec succès!')),
        );
        Navigator.of(context).pop();
      } else {
        final errorMsg = provider.error ?? 'Erreur lors de la création';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMsg),
            duration: const Duration(seconds: 5),
          ),
        );
      }
    }
  }

  String _formatDateForApi(DateTime dt) =>
      '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';

  String _formatDateTimeForApi(DateTime dt) =>
      '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')} ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}:${dt.second.toString().padLeft(2, '0')}';

  String _formatDate(DateTime dt) =>
      '${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}/${dt.year}';

  Future<void> _pickDate(bool isIssued) async {
    final dt = await showDatePicker(
      context: context,
      initialDate: isIssued ? _issuedAt : _dueAt,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (dt != null) {
      setState(() {
        if (isIssued) {
          _issuedAt = dt;
        } else {
          _dueAt = dt;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // If scanner data was passed
    final scannedData =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    if (scannedData != null && _documentNumberController.text.isEmpty) {
      _documentNumberController.text = scannedData['document_number'] ?? '';
      _contactNameController.text = scannedData['contact_name'] ?? '';
      _contactEmailController.text = scannedData['contact_email'] ?? '';
      _notesController.text = scannedData['notes'] ?? '';
      if (scannedData['items'] is List) {
        _items.clear();
        for (final item in scannedData['items']) {
          _items.add(
            _InvoiceItemEntry(
              name: item['name'] ?? '',
              description: item['description'] ?? '',
              quantity: (item['quantity'] as num?)?.toDouble() ?? 1,
              price: (item['price'] as num?)?.toDouble() ?? 0,
            ),
          );
        }
        if (_items.isEmpty) _items.add(_InvoiceItemEntry());
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Nouvelle Facture'),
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
            // Document Number
            TextFormField(
              controller: _documentNumberController,
              decoration: const InputDecoration(
                labelText: 'Numéro de facture',
                prefixIcon: Icon(Icons.tag),
              ),
              validator: (v) => v?.isEmpty == true ? 'Requis' : null,
            ),
            const SizedBox(height: 12),

            // Dates
            Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: () => _pickDate(true),
                    child: InputDecorator(
                      decoration: const InputDecoration(
                        labelText: 'Date d\'émission',
                        prefixIcon: Icon(Icons.calendar_today),
                      ),
                      child: Text(_formatDate(_issuedAt)),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: InkWell(
                    onTap: () => _pickDate(false),
                    child: InputDecorator(
                      decoration: const InputDecoration(
                        labelText: 'Date d\'échéance',
                        prefixIcon: Icon(Icons.event),
                      ),
                      child: Text(_formatDate(_dueAt)),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Contact
            TextFormField(
              controller: _contactNameController,
              decoration: const InputDecoration(
                labelText: 'Nom du client',
                prefixIcon: Icon(Icons.person),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _contactEmailController,
              decoration: const InputDecoration(
                labelText: 'Email du client',
                prefixIcon: Icon(Icons.email),
              ),
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: 20),

            // Items Section
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Articles',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                TextButton.icon(
                  onPressed: () =>
                      setState(() => _items.add(_InvoiceItemEntry())),
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Ajouter'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ...List.generate(_items.length, (i) {
              final item = _items[i];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              initialValue: item.name,
                              decoration: const InputDecoration(
                                labelText: 'Nom',
                                isDense: true,
                              ),
                              onChanged: (v) => item.name = v,
                            ),
                          ),
                          if (_items.length > 1)
                            IconButton(
                              icon: const Icon(
                                Icons.close,
                                color: AppTheme.dangerColor,
                                size: 20,
                              ),
                              onPressed: () =>
                                  setState(() => _items.removeAt(i)),
                            ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              initialValue: item.quantity.toString(),
                              decoration: const InputDecoration(
                                labelText: 'Quantité',
                                isDense: true,
                              ),
                              keyboardType: TextInputType.number,
                              onChanged: (v) => setState(
                                () => item.quantity = double.tryParse(v) ?? 1,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextFormField(
                              initialValue: item.price.toStringAsFixed(2),
                              decoration: const InputDecoration(
                                labelText: 'Prix unitaire',
                                isDense: true,
                              ),
                              keyboardType: TextInputType.number,
                              onChanged: (v) => setState(
                                () => item.price = double.tryParse(v) ?? 0,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Text(
                            item.total.toStringAsFixed(2),
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            }),

            // Subtotal
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Sous-total',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    '${_subtotal.toStringAsFixed(2)} USD',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Notes
            TextFormField(
              controller: _notesController,
              decoration: const InputDecoration(
                labelText: 'Notes',
                prefixIcon: Icon(Icons.note),
              ),
              maxLines: 3,
            ),
          ],
        ),
      ),
    );
  }
}

class _InvoiceItemEntry {
  String name;
  String description;
  double quantity;
  double price;

  _InvoiceItemEntry({
    this.name = '',
    this.description = '',
    this.quantity = 1,
    this.price = 0,
  });

  double get total => quantity * price;
}
