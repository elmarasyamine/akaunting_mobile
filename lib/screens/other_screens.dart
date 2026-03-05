import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/models.dart';
import '../providers/app_data_provider.dart';
import '../theme/app_theme.dart';

// ═══════════════════════════════════════════════════════════
// Items Screen
// ═══════════════════════════════════════════════════════════

class ItemsScreen extends StatefulWidget {
  const ItemsScreen({super.key});

  @override
  State<ItemsScreen> createState() => _ItemsScreenState();
}

class _ItemsScreenState extends State<ItemsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AppDataProvider>().loadItems();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Articles'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => context.read<AppDataProvider>().loadItems(),
          ),
        ],
      ),
      body: Consumer<AppDataProvider>(
        builder: (context, data, _) {
          if (data.itemsLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (data.items.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.inventory_2,
                    size: 64,
                    color: Colors.grey.shade400,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Aucun article',
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () => context.read<AppDataProvider>().loadItems(),
            child: ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: data.items.length,
              itemBuilder: (context, i) {
                final item = data.items[i];
                return Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: AppTheme.primaryColor.withValues(
                        alpha: 0.1,
                      ),
                      child: const Icon(
                        Icons.inventory_2,
                        color: AppTheme.primaryColor,
                      ),
                    ),
                    title: Text(
                      item.name,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: item.description != null
                        ? Text(
                            item.description!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          )
                        : null,
                    trailing: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          item.salePrice.toStringAsFixed(2),
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppTheme.successColor,
                          ),
                        ),
                        Text(
                          'Achat: ${item.purchasePrice.toStringAsFixed(2)}',
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════
// Transactions Screen — full implementation with tabs
// ═══════════════════════════════════════════════════════════

class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({super.key});

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final data = context.read<AppDataProvider>();
      data.loadIncomes();
      data.loadExpenses();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Transactions'),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: const [
            Tab(text: 'Revenus'),
            Tab(text: 'Dépenses'),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              final data = context.read<AppDataProvider>();
              data.loadIncomes();
              data.loadExpenses();
            },
          ),
        ],
      ),
      body: Consumer<AppDataProvider>(
        builder: (context, data, _) {
          if (data.transactionsLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          return TabBarView(
            controller: _tabController,
            children: [
              _buildTransactionList(data.incomes, 'revenus'),
              _buildTransactionList(data.expenses, 'dépenses'),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.of(context).pushNamed('/create-transaction'),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildTransactionList(List<Transaction> txs, String emptyLabel) {
    if (txs.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.swap_horiz, size: 64, color: Colors.grey.shade400),
            const SizedBox(height: 16),
            Text(
              'Aucune $emptyLabel',
              style: TextStyle(color: Colors.grey.shade600),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () async {
        final data = context.read<AppDataProvider>();
        await data.loadIncomes();
        await data.loadExpenses();
      },
      child: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: txs.length,
        itemBuilder: (context, i) => _TransactionCard(transaction: txs[i]),
      ),
    );
  }
}

class _TransactionCard extends StatelessWidget {
  final Transaction transaction;
  const _TransactionCard({required this.transaction});

  @override
  Widget build(BuildContext context) {
    final isIncome = transaction.type == 'income';
    final color = isIncome ? AppTheme.successColor : AppTheme.dangerColor;
    final icon = isIncome ? Icons.arrow_downward : Icons.arrow_upward;
    final sign = isIncome ? '+' : '-';

    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          backgroundColor: color.withValues(alpha: 0.1),
          child: Icon(icon, color: color),
        ),
        title: Text(
          transaction.description?.isNotEmpty == true
              ? transaction.description!
              : (isIncome ? 'Revenu' : 'Dépense'),
          style: const TextStyle(fontWeight: FontWeight.w600),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              transaction.paidAt.split('T').first,
              style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
            ),
            if (transaction.reference != null &&
                transaction.reference!.isNotEmpty)
              Text(
                'Réf: ${transaction.reference}',
                style: TextStyle(color: Colors.grey.shade500, fontSize: 11),
              ),
          ],
        ),
        trailing: Text(
          '$sign${transaction.amount.toStringAsFixed(2)} ${transaction.currencyCode}',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 14,
            color: color,
          ),
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════
// Accounts Screen — with proper empty state
// ═══════════════════════════════════════════════════════════

class AccountsScreen extends StatefulWidget {
  const AccountsScreen({super.key});

  @override
  State<AccountsScreen> createState() => _AccountsScreenState();
}

class _AccountsScreenState extends State<AccountsScreen> {
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await context.read<AppDataProvider>().loadAccounts();
      if (mounted) setState(() => _loading = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Comptes'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () async {
              setState(() => _loading = true);
              await context.read<AppDataProvider>().loadAccounts();
              if (mounted) setState(() => _loading = false);
            },
          ),
        ],
      ),
      body: Consumer<AppDataProvider>(
        builder: (context, data, _) {
          if (_loading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (data.accounts.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.account_balance,
                    size: 64,
                    color: Colors.grey.shade400,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Aucun compte',
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () => context.read<AppDataProvider>().loadAccounts(),
            child: ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: data.accounts.length,
              itemBuilder: (context, i) {
                final account = data.accounts[i];
                return Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: AppTheme.primaryColor.withValues(
                        alpha: 0.1,
                      ),
                      child: const Icon(
                        Icons.account_balance,
                        color: AppTheme.primaryColor,
                      ),
                    ),
                    title: Text(
                      account.name,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('N°${account.number} · ${account.currencyCode}'),
                        if (account.bankName != null &&
                            account.bankName!.isNotEmpty)
                          Text(
                            account.bankName!,
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.grey.shade600,
                            ),
                          ),
                      ],
                    ),
                    trailing: Text(
                      account.openingBalance.toStringAsFixed(2),
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    isThreeLine:
                        account.bankName != null &&
                        account.bankName!.isNotEmpty,
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════
// Categories Screen
// ═══════════════════════════════════════════════════════════

class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key});

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await context.read<AppDataProvider>().loadCategories();
      if (mounted) setState(() => _loading = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Catégories'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () async {
              setState(() => _loading = true);
              await context.read<AppDataProvider>().loadCategories();
              if (mounted) setState(() => _loading = false);
            },
          ),
        ],
      ),
      body: Consumer<AppDataProvider>(
        builder: (context, data, _) {
          if (_loading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (data.categories.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.category, size: 64, color: Colors.grey.shade400),
                  const SizedBox(height: 16),
                  Text(
                    'Aucune catégorie',
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () => context.read<AppDataProvider>().loadCategories(),
            child: ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: data.categories.length,
              itemBuilder: (context, i) {
                final cat = data.categories[i];
                final catColor = cat.color != null
                    ? Color(
                        int.tryParse(cat.color!.replaceFirst('#', '0xFF')) ??
                            0xFF6DA252,
                      )
                    : AppTheme.primaryColor;

                return Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: catColor.withValues(alpha: 0.15),
                      child: Icon(Icons.circle, color: catColor, size: 16),
                    ),
                    title: Text(
                      cat.name,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(
                      cat.type.isNotEmpty
                          ? cat.type[0].toUpperCase() + cat.type.substring(1)
                          : '',
                    ),
                    trailing: Icon(
                      cat.enabled ? Icons.check_circle : Icons.cancel,
                      color: cat.enabled ? AppTheme.successColor : Colors.grey,
                      size: 20,
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
