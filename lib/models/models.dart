// Models
class PaginatedResponse<T> {
  final List<T> data;
  final int currentPage;
  final int lastPage;
  final int total;
  final int perPage;

  PaginatedResponse({
    required this.data,
    required this.currentPage,
    required this.lastPage,
    required this.total,
    required this.perPage,
  });
}

class Contact {
  final int id;
  final int companyId;
  final String type;
  final String name;
  final String? email;
  final String? phone;
  final String? address;
  final String? taxNumber;
  final String? website;
  final String currencyCode;
  final bool enabled;
  final String? reference;
  final String? createdAt;

  Contact({
    required this.id,
    required this.companyId,
    required this.type,
    required this.name,
    this.email,
    this.phone,
    this.address,
    this.taxNumber,
    this.website,
    required this.currencyCode,
    required this.enabled,
    this.reference,
    this.createdAt,
  });

  factory Contact.fromJson(Map<String, dynamic> json) {
    return Contact(
      id: json['id'] ?? 0,
      companyId: json['company_id'] ?? 0,
      type: json['type'] ?? '',
      name: json['name'] ?? '',
      email: json['email'],
      phone: json['phone'],
      address: json['address'],
      taxNumber: json['tax_number'],
      website: json['website'],
      currencyCode: json['currency_code'] ?? 'USD',
      enabled: json['enabled'] == 1 || json['enabled'] == true,
      reference: json['reference'],
      createdAt: json['created_at'],
    );
  }

  Map<String, dynamic> toJson() => {
    'type': type,
    'name': name,
    'email': email,
    'phone': phone,
    'address': address,
    'tax_number': taxNumber,
    'website': website,
    'currency_code': currencyCode,
    'enabled': enabled ? 1 : 0,
    'reference': reference,
  };
}

class Item {
  final int id;
  final int companyId;
  final String name;
  final String? description;
  final double salePrice;
  final double purchasePrice;
  final int? categoryId;
  final bool enabled;
  final String? createdAt;
  final List<Tax>? taxes;

  Item({
    required this.id,
    required this.companyId,
    required this.name,
    this.description,
    required this.salePrice,
    required this.purchasePrice,
    this.categoryId,
    required this.enabled,
    this.createdAt,
    this.taxes,
  });

  factory Item.fromJson(Map<String, dynamic> json) {
    return Item(
      id: json['id'] ?? 0,
      companyId: json['company_id'] ?? 0,
      name: json['name'] ?? '',
      description: json['description'],
      salePrice: _toDouble(json['sale_price']),
      purchasePrice: _toDouble(json['purchase_price']),
      categoryId: json['category_id'],
      enabled: json['enabled'] == 1 || json['enabled'] == true,
      createdAt: json['created_at'],
      taxes: json['taxes'] != null
          ? (json['taxes'] as List).map((t) => Tax.fromJson(t)).toList()
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
    'name': name,
    'description': description,
    'sale_price': salePrice,
    'purchase_price': purchasePrice,
    'category_id': categoryId,
    'enabled': enabled ? 1 : 0,
  };
}

class Document {
  final int id;
  final int companyId;
  final String type;
  final String documentNumber;
  final String? orderNumber;
  final String status;
  final String issuedAt;
  final String dueAt;
  final double amount;
  final String currencyCode;
  final double currencyRate;
  final int? contactId;
  final String? contactName;
  final String? contactEmail;
  final String? notes;
  final String? footer;
  final int? categoryId;
  final String? createdAt;
  final List<DocumentItem>? items;
  final List<DocumentTotal>? totals;

  Document({
    required this.id,
    required this.companyId,
    required this.type,
    required this.documentNumber,
    this.orderNumber,
    required this.status,
    required this.issuedAt,
    required this.dueAt,
    required this.amount,
    required this.currencyCode,
    required this.currencyRate,
    this.contactId,
    this.contactName,
    this.contactEmail,
    this.notes,
    this.footer,
    this.categoryId,
    this.createdAt,
    this.items,
    this.totals,
  });

  factory Document.fromJson(Map<String, dynamic> json) {
    return Document(
      id: json['id'] ?? 0,
      companyId: json['company_id'] ?? 0,
      type: json['type'] ?? '',
      documentNumber: json['document_number'] ?? '',
      orderNumber: json['order_number'],
      status: json['status'] ?? '',
      issuedAt: json['issued_at'] ?? '',
      dueAt: json['due_at'] ?? '',
      amount: _toDouble(json['amount']),
      currencyCode: json['currency_code'] ?? 'USD',
      currencyRate: _toDouble(json['currency_rate'], fallback: 1.0),
      contactId: json['contact_id'],
      contactName: json['contact_name'],
      contactEmail: json['contact_email'],
      notes: json['notes'],
      footer: json['footer'],
      categoryId: json['category_id'],
      createdAt: json['created_at'],
      items: json['items'] != null
          ? (json['items']['data'] is List
                ? (json['items']['data'] as List)
                      .map((i) => DocumentItem.fromJson(i))
                      .toList()
                : null)
          : null,
      totals: json['totals'] != null
          ? (json['totals']['data'] is List
                ? (json['totals']['data'] as List)
                      .map((t) => DocumentTotal.fromJson(t))
                      .toList()
                : null)
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
    'type': type,
    'document_number': documentNumber,
    'order_number': orderNumber,
    'status': status,
    'issued_at': issuedAt,
    'due_at': dueAt,
    'amount': amount,
    'currency_code': currencyCode,
    'currency_rate': currencyRate,
    'contact_id': contactId,
    'contact_name': contactName,
    'contact_email': contactEmail,
    'notes': notes,
    'footer': footer,
    'category_id': categoryId,
  };
}

class DocumentItem {
  final int id;
  final String type;
  final int? itemId;
  final String name;
  final String? description;
  final String? sku;
  final double quantity;
  final double price;
  final double total;
  final double tax;
  final double discountRate;
  final String discountType;

  DocumentItem({
    required this.id,
    required this.type,
    this.itemId,
    required this.name,
    this.description,
    this.sku,
    required this.quantity,
    required this.price,
    required this.total,
    required this.tax,
    required this.discountRate,
    required this.discountType,
  });

  factory DocumentItem.fromJson(Map<String, dynamic> json) {
    return DocumentItem(
      id: json['id'] ?? 0,
      type: json['type'] ?? '',
      itemId: json['item_id'],
      name: json['name'] ?? '',
      description: json['description'],
      sku: json['sku'],
      quantity: _toDouble(json['quantity']),
      price: _toDouble(json['price']),
      total: _toDouble(json['total']),
      tax: _toDouble(json['tax']),
      discountRate: _toDouble(json['discount_rate']),
      discountType: json['discount_type'] ?? 'normal',
    );
  }
}

class DocumentTotal {
  final int id;
  final String type;
  final String code;
  final String name;
  final double amount;
  final int sortOrder;

  DocumentTotal({
    required this.id,
    required this.type,
    required this.code,
    required this.name,
    required this.amount,
    required this.sortOrder,
  });

  factory DocumentTotal.fromJson(Map<String, dynamic> json) {
    return DocumentTotal(
      id: json['id'] ?? 0,
      type: json['type'] ?? '',
      code: json['code'] ?? '',
      name: json['name'] ?? '',
      amount: _toDouble(json['amount']),
      sortOrder: json['sort_order'] ?? 0,
    );
  }
}

class Category {
  final int id;
  final int companyId;
  final String name;
  final String type;
  final String? color;
  final bool enabled;

  Category({
    required this.id,
    required this.companyId,
    required this.name,
    required this.type,
    this.color,
    required this.enabled,
  });

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['id'] ?? 0,
      companyId: json['company_id'] ?? 0,
      name: json['name'] ?? '',
      type: json['type'] ?? '',
      color: json['color'],
      enabled: json['enabled'] == 1 || json['enabled'] == true,
    );
  }
}

class Currency {
  final int id;
  final int companyId;
  final String name;
  final String code;
  final double rate;
  final String? symbol;
  final int precision;
  final String? thousandSeparator;
  final String? decimalMark;
  final bool enabled;

  Currency({
    required this.id,
    required this.companyId,
    required this.name,
    required this.code,
    required this.rate,
    this.symbol,
    required this.precision,
    this.thousandSeparator,
    this.decimalMark,
    required this.enabled,
  });

  factory Currency.fromJson(Map<String, dynamic> json) {
    return Currency(
      id: json['id'] ?? 0,
      companyId: json['company_id'] ?? 0,
      name: json['name'] ?? '',
      code: json['code'] ?? '',
      rate: _toDouble(json['rate'], fallback: 1.0),
      symbol: json['symbol'],
      precision: json['precision'] ?? 2,
      thousandSeparator: json['thousand_separator'],
      decimalMark: json['decimal_mark'],
      enabled: json['enabled'] == 1 || json['enabled'] == true,
    );
  }
}

class Tax {
  final int id;
  final int companyId;
  final String name;
  final double rate;
  final String type;
  final bool enabled;

  Tax({
    required this.id,
    required this.companyId,
    required this.name,
    required this.rate,
    required this.type,
    required this.enabled,
  });

  factory Tax.fromJson(Map<String, dynamic> json) {
    return Tax(
      id: json['id'] ?? 0,
      companyId: json['company_id'] ?? 0,
      name: json['name'] ?? '',
      rate: _toDouble(json['rate']),
      type: json['type'] ?? 'normal',
      enabled: json['enabled'] == 1 || json['enabled'] == true,
    );
  }
}

class Account {
  final int id;
  final int companyId;
  final String name;
  final String number;
  final String currencyCode;
  final double openingBalance;
  final String? bankName;
  final String? bankPhone;
  final String? bankAddress;
  final bool enabled;

  Account({
    required this.id,
    required this.companyId,
    required this.name,
    required this.number,
    required this.currencyCode,
    required this.openingBalance,
    this.bankName,
    this.bankPhone,
    this.bankAddress,
    required this.enabled,
  });

  factory Account.fromJson(Map<String, dynamic> json) {
    return Account(
      id: json['id'] ?? 0,
      companyId: json['company_id'] ?? 0,
      name: json['name'] ?? '',
      number: json['number'] ?? '',
      currencyCode: json['currency_code'] ?? 'USD',
      openingBalance: _toDouble(json['opening_balance']),
      bankName: json['bank_name'],
      bankPhone: json['bank_phone'],
      bankAddress: json['bank_address'],
      enabled: json['enabled'] == 1 || json['enabled'] == true,
    );
  }
}

class Transaction {
  final int id;
  final int companyId;
  final String type;
  final int accountId;
  final String paidAt;
  final double amount;
  final String currencyCode;
  final double currencyRate;
  final int? contactId;
  final String? description;
  final int categoryId;
  final String? reference;
  final String paymentMethod;
  final int? documentId;

  Transaction({
    required this.id,
    required this.companyId,
    required this.type,
    required this.accountId,
    required this.paidAt,
    required this.amount,
    required this.currencyCode,
    required this.currencyRate,
    this.contactId,
    this.description,
    required this.categoryId,
    this.reference,
    required this.paymentMethod,
    this.documentId,
  });

  factory Transaction.fromJson(Map<String, dynamic> json) {
    return Transaction(
      id: json['id'] ?? 0,
      companyId: json['company_id'] ?? 0,
      type: json['type'] ?? '',
      accountId: json['account_id'] ?? 0,
      paidAt: json['paid_at'] ?? '',
      amount: _toDouble(json['amount']),
      currencyCode: json['currency_code'] ?? 'USD',
      currencyRate: _toDouble(json['currency_rate'], fallback: 1.0),
      contactId: json['contact_id'],
      description: json['description'],
      categoryId: json['category_id'] ?? 0,
      reference: json['reference'],
      paymentMethod: json['payment_method'] ?? 'offlinepayment.cash.1',
      documentId: json['document_id'],
    );
  }

  Map<String, dynamic> toJson() => {
    'type': type,
    'account_id': accountId,
    'paid_at': paidAt,
    'amount': amount,
    'currency_code': currencyCode,
    'currency_rate': currencyRate,
    'contact_id': contactId,
    'description': description,
    'category_id': categoryId,
    'reference': reference,
    'payment_method': paymentMethod,
    'document_id': documentId,
  };
}

// Helper to safely parse doubles
double _toDouble(dynamic value, {double fallback = 0.0}) {
  if (value == null) return fallback;
  if (value is double) return value;
  if (value is int) return value.toDouble();
  if (value is String) return double.tryParse(value) ?? fallback;
  return fallback;
}
