import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/api_service.dart';

class AppDataProvider extends ChangeNotifier {
  final ApiService _api = ApiService();

  // Dashboard data
  bool _dashboardLoading = false;
  Map<String, dynamic>? _dashboardData;

  // Documents
  bool _documentsLoading = false;
  List<Document> _invoices = [];
  List<Document> _bills = [];
  int _invoicesTotal = 0;
  int _billsTotal = 0;

  // Contacts
  bool _contactsLoading = false;
  List<Contact> _customers = [];
  List<Contact> _vendors = [];

  // Items
  bool _itemsLoading = false;
  List<Item> _items = [];

  // Categories
  List<Category> _categories = [];

  // Accounts
  List<Account> _accounts = [];

  // Transactions
  bool _transactionsLoading = false;
  List<Transaction> _incomes = [];
  List<Transaction> _expenses = [];
  int _incomesTotal = 0;
  int _expensesTotal = 0;

  // Error
  String? _error;

  // Getters
  bool get dashboardLoading => _dashboardLoading;
  Map<String, dynamic>? get dashboardData => _dashboardData;

  bool get documentsLoading => _documentsLoading;
  List<Document> get invoices => _invoices;
  List<Document> get bills => _bills;
  int get invoicesTotal => _invoicesTotal;
  int get billsTotal => _billsTotal;

  bool get contactsLoading => _contactsLoading;
  List<Contact> get customers => _customers;
  List<Contact> get vendors => _vendors;

  bool get itemsLoading => _itemsLoading;
  List<Item> get items => _items;

  List<Category> get categories => _categories;
  List<Account> get accounts => _accounts;

  bool get transactionsLoading => _transactionsLoading;
  List<Transaction> get incomes => _incomes;
  List<Transaction> get expenses => _expenses;
  int get incomesTotal => _incomesTotal;
  int get expensesTotal => _expensesTotal;

  String? get error => _error;

  // ─── Dashboard ───
  Future<void> loadDashboard() async {
    _dashboardLoading = true;
    _error = null;
    notifyListeners();

    try {
      _dashboardData = await _api.getDashboardData();
      _dashboardLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _dashboardLoading = false;
      notifyListeners();
    }
  }

  // ─── Invoices ───
  Future<void> loadInvoices({int page = 1}) async {
    _documentsLoading = true;
    notifyListeners();

    try {
      final result = await _api.getDocuments(type: 'invoice', page: page);
      _invoices = result.data;
      _invoicesTotal = result.total;
      _documentsLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _documentsLoading = false;
      notifyListeners();
    }
  }

  // ─── Bills ───
  Future<void> loadBills({int page = 1}) async {
    _documentsLoading = true;
    notifyListeners();

    try {
      final result = await _api.getDocuments(type: 'bill', page: page);
      _bills = result.data;
      _billsTotal = result.total;
      _documentsLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _documentsLoading = false;
      notifyListeners();
    }
  }

  // ─── Contacts ───
  Future<void> loadCustomers({int page = 1}) async {
    _contactsLoading = true;
    notifyListeners();

    try {
      final result = await _api.getContacts(type: 'customer', page: page);
      _customers = result.data;
      _contactsLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _contactsLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadVendors({int page = 1}) async {
    _contactsLoading = true;
    notifyListeners();

    try {
      final result = await _api.getContacts(type: 'vendor', page: page);
      _vendors = result.data;
      _contactsLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _contactsLoading = false;
      notifyListeners();
    }
  }

  // ─── Items ───
  Future<void> loadItems({int page = 1}) async {
    _itemsLoading = true;
    notifyListeners();

    try {
      final result = await _api.getItems(page: page);
      _items = result.data;
      _itemsLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _itemsLoading = false;
      notifyListeners();
    }
  }

  // ─── Categories ───
  Future<void> loadCategories() async {
    try {
      final result = await _api.getCategories();
      _categories = result.data;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
    }
  }

  // ─── Accounts ───
  Future<void> loadAccounts() async {
    try {
      final result = await _api.getAccounts();
      _accounts = result.data;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
    }
  }

  // ─── Transactions ───
  Future<void> loadIncomes({int page = 1}) async {
    _transactionsLoading = true;
    notifyListeners();

    try {
      final result = await _api.getTransactions(type: 'income', page: page);
      _incomes = result.data;
      _incomesTotal = result.total;
      _transactionsLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _transactionsLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadExpenses({int page = 1}) async {
    _transactionsLoading = true;
    notifyListeners();

    try {
      final result = await _api.getTransactions(type: 'expense', page: page);
      _expenses = result.data;
      _expensesTotal = result.total;
      _transactionsLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _transactionsLoading = false;
      notifyListeners();
    }
  }

  Future<Transaction?> createTransaction(Map<String, dynamic> data) async {
    try {
      final tx = await _api.createTransaction(data);
      if (data['type'] == 'income') {
        await loadIncomes();
      } else {
        await loadExpenses();
      }
      return tx;
    } catch (e) {
      _error = _extractErrorMessage(e);
      notifyListeners();
      return null;
    }
  }

  // ─── CRUD Operations ───
  Future<Document?> createInvoice(Map<String, dynamic> data) async {
    try {
      data['type'] = 'invoice';
      final doc = await _api.createDocument(data);
      await loadInvoices();
      return doc;
    } catch (e) {
      _error = _extractErrorMessage(e);
      notifyListeners();
      return null;
    }
  }

  Future<Contact?> createContact(Map<String, dynamic> data) async {
    try {
      final contact = await _api.createContact(data);
      if (data['type'] == 'customer') {
        await loadCustomers();
      } else {
        await loadVendors();
      }
      return contact;
    } catch (e) {
      _error = _extractErrorMessage(e);
      notifyListeners();
      return null;
    }
  }

  Future<bool> deleteDocument(int id) async {
    try {
      await _api.deleteDocument(id);
      await loadInvoices();
      await loadBills();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  String _extractErrorMessage(Object e) {
    if (e is DioException && e.response?.data is Map) {
      final data = e.response!.data as Map;
      if (data.containsKey('message')) {
        return data['message'].toString();
      }
    }
    return e.toString();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
