import 'package:flutter/material.dart';

import '../services/api_service.dart';
import '../theme.dart';
import 'tenant_details_screen.dart';
import 'tenant_form_screen.dart';

class TenantsListScreen extends StatefulWidget {
  static const String routeName = '/tenants';

  const TenantsListScreen({super.key});

  @override
  State<TenantsListScreen> createState() => _TenantsListScreenState();
}

class _TenantsListScreenState extends State<TenantsListScreen> {
  final _api = ApiService();
  List<dynamic> _tenants = [];
  bool _loading = true;
  final String _statusFilter = '';
  String _search = '';
  bool _changed = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final initialSearch = ModalRoute.of(context)?.settings.arguments as String?;
    if (initialSearch != null && _search.isEmpty) {
      _search = initialSearch;
    }
    _loadTenants();
  }

  Future<void> _loadTenants() async {
    setState(() => _loading = true);
    try {
      final tenants =
          await _api.fetchTenants(search: _search, status: _statusFilter);
      if (!mounted) return;
      setState(() {
        _tenants = tenants;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    // ignore: deprecated_member_use
    return WillPopScope(
      onWillPop: () async {
        Navigator.of(context).pop(_changed);
        return false;
      },
      child: Scaffold(
        backgroundColor: AppColors.backgroundLight,
        appBar: AppBar(
          title: const Text('Tenants'),
        ),
        floatingActionButton: FloatingActionButton(
          backgroundColor: AppColors.accentGold,
          onPressed: () {
            Navigator.of(context)
                .pushNamed(TenantFormScreen.routeName)
                .then((reloaded) {
              if (reloaded == true) {
                _changed = true;
                _loadTenants();
              }
            });
          },
          child: const Icon(Icons.add),
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: TextField(
                decoration: const InputDecoration(
                  hintText: 'Search tenants by name',
                  prefixIcon: Icon(Icons.search),
                ),
                onChanged: (value) {
                  _search = value;
                  _loadTenants();
                },
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: _tenants.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (context, index) {
                        final tenant = _tenants[index] as Map<String, dynamic>;
                        final status = (tenant['status'] ?? 'active') as String;

                        Color badgeColor;
                        String statusLabel;

                        switch (status) {
                          case 'expiring':
                            badgeColor = Colors.orange.shade400;
                            statusLabel = 'Expiring Soon';
                            break;
                          case 'overdue':
                            badgeColor = Colors.redAccent;
                            statusLabel = 'Overdue';
                            break;
                          default:
                            badgeColor = Colors.green.shade500;
                            statusLabel = 'Active';
                        }

                        return Card(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: ListTile(
                            onTap: () {
                              Navigator.of(context).pushNamed(
                                TenantDetailsScreen.routeName,
                                arguments: tenant['id'],
                              );
                            },
                            leading: CircleAvatar(
                              backgroundColor:
                                  AppColors.primary.withValues(alpha: 0.12),
                              child: Text(
                                (tenant['name'] as String)
                                    .substring(0, 1)
                                    .toUpperCase(),
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primary,
                                ),
                              ),
                            ),
                            title: Text(
                              tenant['name'] ?? '',
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: badgeColor.withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    statusLabel,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: badgeColor,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            trailing: const Icon(Icons.chevron_right),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
