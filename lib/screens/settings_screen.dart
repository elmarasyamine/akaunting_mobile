import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final api = ApiService();

    return Scaffold(
      appBar: AppBar(title: const Text('Paramètres')),
      body: ListView(
        children: [
          // Connection info
          const _SectionHeader('Connexion'),
          ListTile(
            leading: const Icon(Icons.dns, color: AppTheme.primaryColor),
            title: const Text('Serveur'),
            subtitle: Text(
              api.baseUrl.isNotEmpty ? api.baseUrl : 'Non configuré',
            ),
          ),
          ListTile(
            leading: const Icon(Icons.email, color: AppTheme.primaryColor),
            title: const Text('Email'),
            subtitle: Text(api.email.isNotEmpty ? api.email : 'Non configuré'),
          ),
          ListTile(
            leading: const Icon(Icons.business, color: AppTheme.primaryColor),
            title: const Text('ID Entreprise'),
            subtitle: Text('${api.companyId}'),
          ),
          const Divider(),

          // App info
          const _SectionHeader('Application'),
          const ListTile(
            leading: Icon(Icons.info_outline, color: AppTheme.primaryColor),
            title: Text('Version'),
            subtitle: Text('1.0.0'),
          ),
          const ListTile(
            leading: Icon(Icons.code, color: AppTheme.primaryColor),
            title: Text('API'),
            subtitle: Text('Akaunting REST API v1'),
          ),
          const Divider(),

          // About
          const _SectionHeader('À propos'),
          const ListTile(
            leading: Icon(
              Icons.account_balance_wallet,
              color: AppTheme.primaryColor,
            ),
            title: Text('Akaunting Mobile'),
            subtitle: Text(
              'Application mobile pour la gestion comptable Akaunting.',
            ),
          ),
          const Divider(),

          // Logout
          ListTile(
            leading: const Icon(Icons.logout, color: AppTheme.dangerColor),
            title: const Text(
              'Déconnexion',
              style: TextStyle(color: AppTheme.dangerColor),
            ),
            onTap: () async {
              final confirm = await showDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('Déconnexion'),
                  content: const Text(
                    'Voulez-vous vraiment vous déconnecter ?',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.of(ctx).pop(false),
                      child: const Text('Annuler'),
                    ),
                    TextButton(
                      onPressed: () => Navigator.of(ctx).pop(true),
                      style: TextButton.styleFrom(
                        foregroundColor: AppTheme.dangerColor,
                      ),
                      child: const Text('Déconnexion'),
                    ),
                  ],
                ),
              );

              if (confirm == true && context.mounted) {
                await context.read<AuthProvider>().logout();
                if (context.mounted) {
                  Navigator.of(context).pushReplacementNamed('/login');
                }
              }
            },
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader(this.title);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.bold,
          color: AppTheme.primaryColor,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}
