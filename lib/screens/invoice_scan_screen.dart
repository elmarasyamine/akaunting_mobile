import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Quick invoice entry screen — manual data entry
/// that forwards to the create-invoice screen.
class InvoiceScanScreen extends StatefulWidget {
  const InvoiceScanScreen({super.key});

  @override
  State<InvoiceScanScreen> createState() => _InvoiceScanScreenState();
}

class _InvoiceScanScreenState extends State<InvoiceScanScreen> {
  final _invoiceNumberController = TextEditingController();
  final _companyNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _notesController = TextEditingController();

  final List<_QuickItem> _items = [_QuickItem()];

  @override
  void dispose() {
    _invoiceNumberController.dispose();
    _companyNameController.dispose();
    _emailController.dispose();
    _notesController.dispose();
    for (final item in _items) {
      item.dispose();
    }
    super.dispose();
  }

  void _addItem() => setState(() => _items.add(_QuickItem()));

  void _removeItem(int index) {
    if (_items.length > 1) {
      _items[index].dispose();
      setState(() => _items.removeAt(index));
    }
  }

  void _createInvoice() {
    final parsedItems = _items
        .where((i) => i.nameController.text.isNotEmpty)
        .map(
          (i) => {
            'name': i.nameController.text,
            'description': '',
            'quantity': double.tryParse(i.qtyController.text) ?? 1,
            'price': double.tryParse(i.priceController.text) ?? 0,
          },
        )
        .toList();

    final data = <String, dynamic>{
      'document_number': _invoiceNumberController.text,
      'contact_name': _companyNameController.text,
      'contact_email': _emailController.text,
      'notes': _notesController.text,
      'items': parsedItems,
    };

    Navigator.of(
      context,
    ).pushReplacementNamed('/create-invoice', arguments: data);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Saisie rapide'),
        actions: [
          TextButton.icon(
            onPressed: _createInvoice,
            icon: const Icon(Icons.arrow_forward, color: Colors.white),
            label: const Text('Créer', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Header info card
          Card(
            color: AppTheme.primaryColor.withValues(alpha: 0.08),
            elevation: 0,
            child: const Padding(
              padding: EdgeInsets.all(16),
              child: Row(
                children: [
                  Icon(Icons.edit_note, color: AppTheme.primaryColor, size: 32),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Saisie rapide de facture',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppTheme.primaryDark,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Entrez les informations puis appuyez sur Créer pour ouvrir le formulaire complet.',
                          style: TextStyle(fontSize: 12, color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Invoice number
          TextFormField(
            controller: _invoiceNumberController,
            decoration: const InputDecoration(
              labelText: 'Numéro de facture',
              prefixIcon: Icon(Icons.tag),
              hintText: 'INV-00001',
            ),
          ),
          const SizedBox(height: 12),

          // Contact
          TextFormField(
            controller: _companyNameController,
            decoration: const InputDecoration(
              labelText: 'Nom du client / entreprise',
              prefixIcon: Icon(Icons.business),
            ),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _emailController,
            decoration: const InputDecoration(
              labelText: 'Email du client',
              prefixIcon: Icon(Icons.email),
            ),
            keyboardType: TextInputType.emailAddress,
          ),
          const SizedBox(height: 20),

          // Items
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Articles',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              TextButton.icon(
                onPressed: _addItem,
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
                            controller: item.nameController,
                            decoration: const InputDecoration(
                              labelText: 'Nom de l\'article',
                              isDense: true,
                            ),
                          ),
                        ),
                        if (_items.length > 1)
                          IconButton(
                            icon: const Icon(
                              Icons.close,
                              color: AppTheme.dangerColor,
                              size: 20,
                            ),
                            onPressed: () => _removeItem(i),
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: item.qtyController,
                            decoration: const InputDecoration(
                              labelText: 'Qté',
                              isDense: true,
                            ),
                            keyboardType: TextInputType.number,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextFormField(
                            controller: item.priceController,
                            decoration: const InputDecoration(
                              labelText: 'Prix unitaire',
                              isDense: true,
                            ),
                            keyboardType: TextInputType.number,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          }),

          const SizedBox(height: 12),

          // Notes
          TextFormField(
            controller: _notesController,
            decoration: const InputDecoration(
              labelText: 'Notes',
              prefixIcon: Icon(Icons.notes),
              alignLabelWithHint: true,
            ),
            maxLines: 3,
          ),
          const SizedBox(height: 24),

          // Create Button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _createInvoice,
              icon: const Icon(Icons.receipt_long),
              label: const Text('Créer la facture'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickItem {
  final nameController = TextEditingController();
  final qtyController = TextEditingController(text: '1');
  final priceController = TextEditingController(text: '0.00');

  void dispose() {
    nameController.dispose();
    qtyController.dispose();
    priceController.dispose();
  }
}
