import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/models.dart';
import '../providers/app_data_provider.dart';
import '../providers/auth_provider.dart';
import '../theme/app_theme.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AppDataProvider>().loadDashboard();
    });
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      const _DashboardTab(),
      const _InvoicesTab(),
      const _ContactsTab(),
      const _MoreTab(),
    ];

    return Scaffold(
      body: pages[_currentIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (i) => setState(() => _currentIndex = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard),
            label: 'Tableau de bord',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long),
            label: 'Factures',
          ),
          NavigationDestination(
            icon: Icon(Icons.people_outline),
            selectedIcon: Icon(Icons.people),
            label: 'Contacts',
          ),
          NavigationDestination(
            icon: Icon(Icons.more_horiz),
            selectedIcon: Icon(Icons.more_horiz),
            label: 'Plus',
          ),
        ],
      ),
    );
  }
}

// ─── Dashboard Tab ───
class _DashboardTab extends StatelessWidget {
  const _DashboardTab();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tableau de bord'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => context.read<AppDataProvider>().loadDashboard(),
          ),
        ],
      ),
      body: Consumer<AppDataProvider>(
        builder: (context, data, _) {
          if (data.dashboardLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (data.dashboardData == null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.cloud_off, size: 64, color: Colors.grey.shade400),
                  const SizedBox(height: 16),
                  const Text('Impossible de charger les données'),
                  const SizedBox(height: 8),
                  ElevatedButton(
                    onPressed: () => data.loadDashboard(),
                    child: const Text('Réessayer'),
                  ),
                ],
              ),
            );
          }

          final dd = data.dashboardData!;
          final totalInvoices = dd['total_invoices'] as int;
          final totalBills = dd['total_bills'] as int;
          final totalCustomers = dd['total_customers'] as int;
          final totalVendors = dd['total_vendors'] as int;
          final invoices = dd['invoices'] as PaginatedResponse<Document>;
          final accounts = dd['accounts'] as PaginatedResponse<Account>;

          return RefreshIndicator(
            onRefresh: () => data.loadDashboard(),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Summary Cards
                Row(
                  children: [
                    Expanded(
                      child: _SummaryCard(
                        title: 'Factures',
                        value: '$totalInvoices',
                        icon: Icons.receipt_long,
                        color: AppTheme.infoColor,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _SummaryCard(
                        title: 'Dépenses',
                        value: '$totalBills',
                        icon: Icons.shopping_cart,
                        color: AppTheme.warningColor,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _SummaryCard(
                        title: 'Clients',
                        value: '$totalCustomers',
                        icon: Icons.people,
                        color: AppTheme.successColor,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _SummaryCard(
                        title: 'Fournisseurs',
                        value: '$totalVendors',
                        icon: Icons.local_shipping,
                        color: AppTheme.accentColor,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Accounts
                if (accounts.data.isNotEmpty) ...[
                  const Text(
                    'Comptes',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  ...accounts.data.map(
                    (a) => Card(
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
                          a.name,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text('N°${a.number} · ${a.currencyCode}'),
                        trailing: Text(
                          a.bankName ?? '',
                          style: TextStyle(
                            color: Colors.grey.shade600,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],

                // Recent Invoices
                const Text(
                  'Dernières factures',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                if (invoices.data.isEmpty)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Center(
                        child: Column(
                          children: [
                            Icon(
                              Icons.receipt_long,
                              size: 48,
                              color: Colors.grey.shade400,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Aucune facture',
                              style: TextStyle(color: Colors.grey.shade600),
                            ),
                          ],
                        ),
                      ),
                    ),
                  )
                else
                  ...invoices.data.map((doc) => _DocumentCard(document: doc)),
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.of(context).pushNamed('/scan'),
        icon: const Icon(Icons.document_scanner),
        label: const Text('Scanner'),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _SummaryCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Icon(icon, color: color, size: 28),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: TextStyle(
                fontSize: 13,
                color: Colors.grey.shade600,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DocumentCard extends StatelessWidget {
  final Document document;
  const _DocumentCard({required this.document});

  @override
  Widget build(BuildContext context) {
    final statusColor = AppTheme.statusColor(document.status);

    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          backgroundColor: statusColor.withValues(alpha: 0.1),
          child: Icon(Icons.receipt, color: statusColor),
        ),
        title: Text(
          document.documentNumber,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (document.contactName != null)
              Text(
                document.contactName!,
                style: TextStyle(color: Colors.grey.shade700, fontSize: 13),
              ),
            Text(
              document.issuedAt.split('T').first,
              style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
            ),
          ],
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              '${document.amount.toStringAsFixed(2)} ${document.currencyCode}',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
            ),
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: statusColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                document.status.toUpperCase(),
                style: TextStyle(
                  color: statusColor,
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        onTap: () {
          Navigator.of(
            context,
          ).pushNamed('/document-detail', arguments: document);
        },
      ),
    );
  }
}

// ─── Invoices Tab ───
class _InvoicesTab extends StatefulWidget {
  const _InvoicesTab();

  @override
  State<_InvoicesTab> createState() => _InvoicesTabState();
}

class _InvoicesTabState extends State<_InvoicesTab>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final data = context.read<AppDataProvider>();
      data.loadInvoices();
      data.loadBills();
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
        title: const Text('Documents'),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: const [
            Tab(text: 'Factures'),
            Tab(text: 'Dépenses'),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              final data = context.read<AppDataProvider>();
              data.loadInvoices();
              data.loadBills();
            },
          ),
        ],
      ),
      body: Consumer<AppDataProvider>(
        builder: (context, data, _) {
          if (data.documentsLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          return TabBarView(
            controller: _tabController,
            children: [
              _buildDocumentList(data.invoices, 'factures'),
              _buildDocumentList(data.bills, 'dépenses'),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.of(context).pushNamed('/create-invoice'),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildDocumentList(List<Document> docs, String emptyLabel) {
    if (docs.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.receipt_long, size: 64, color: Colors.grey.shade400),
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
        await data.loadInvoices();
        await data.loadBills();
      },
      child: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: docs.length,
        itemBuilder: (context, i) => _DocumentCard(document: docs[i]),
      ),
    );
  }
}

// ─── Contacts Tab ───
class _ContactsTab extends StatefulWidget {
  const _ContactsTab();

  @override
  State<_ContactsTab> createState() => _ContactsTabState();
}

class _ContactsTabState extends State<_ContactsTab>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final data = context.read<AppDataProvider>();
      data.loadCustomers();
      data.loadVendors();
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
        title: const Text('Contacts'),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: const [
            Tab(text: 'Clients'),
            Tab(text: 'Fournisseurs'),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              final data = context.read<AppDataProvider>();
              data.loadCustomers();
              data.loadVendors();
            },
          ),
        ],
      ),
      body: Consumer<AppDataProvider>(
        builder: (context, data, _) {
          if (data.contactsLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          return TabBarView(
            controller: _tabController,
            children: [
              _buildContactList(data.customers, 'clients'),
              _buildContactList(data.vendors, 'fournisseurs'),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.of(context).pushNamed('/create-contact'),
        child: const Icon(Icons.person_add),
      ),
    );
  }

  Widget _buildContactList(List<Contact> contacts, String emptyLabel) {
    if (contacts.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.people_outline, size: 64, color: Colors.grey.shade400),
            const SizedBox(height: 16),
            Text(
              'Aucun $emptyLabel',
              style: TextStyle(color: Colors.grey.shade600),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: contacts.length,
      itemBuilder: (context, i) {
        final c = contacts[i];
        return Card(
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: AppTheme.primaryColor.withValues(alpha: 0.1),
              child: Text(
                c.name.isNotEmpty ? c.name[0].toUpperCase() : '?',
                style: const TextStyle(
                  color: AppTheme.primaryColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            title: Text(
              c.name,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            subtitle: Text(c.email ?? c.phone ?? ''),
            trailing: Icon(
              c.enabled ? Icons.check_circle : Icons.cancel,
              color: c.enabled ? AppTheme.successColor : Colors.grey,
              size: 20,
            ),
          ),
        );
      },
    );
  }
}

// ─── More Tab ───
class _MoreTab extends StatelessWidget {
  const _MoreTab();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Plus')),
      body: ListView(
        children: [
          _MoreTile(
            icon: Icons.inventory_2,
            title: 'Articles',
            onTap: () => Navigator.of(context).pushNamed('/items'),
          ),
          _MoreTile(
            icon: Icons.account_balance,
            title: 'Comptes',
            onTap: () => Navigator.of(context).pushNamed('/accounts'),
          ),
          _MoreTile(
            icon: Icons.swap_horiz,
            title: 'Transactions',
            onTap: () => Navigator.of(context).pushNamed('/transactions'),
          ),
          _MoreTile(
            icon: Icons.category,
            title: 'Catégories',
            onTap: () => Navigator.of(context).pushNamed('/categories'),
          ),
          _MoreTile(
            icon: Icons.document_scanner,
            title: 'Scanner une facture',
            onTap: () => Navigator.of(context).pushNamed('/scan'),
          ),
          const Divider(),
          _MoreTile(
            icon: Icons.settings,
            title: 'Paramètres',
            onTap: () {
              Navigator.of(context).pushNamed('/settings');
            },
          ),
          _MoreTile(
            icon: Icons.logout,
            title: 'Déconnexion',
            color: AppTheme.dangerColor,
            onTap: () async {
              await context.read<AuthProvider>().logout();
              if (context.mounted) {
                Navigator.of(context).pushReplacementNamed('/login');
              }
            },
          ),
        ],
      ),
    );
  }
}

class _MoreTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final Color? color;

  const _MoreTile({
    required this.icon,
    required this.title,
    required this.onTap,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: color ?? AppTheme.primaryColor),
      title: Text(title, style: TextStyle(color: color)),
      trailing: Icon(Icons.chevron_right, color: Colors.grey.shade400),
      onTap: onTap,
    );
  }
}
