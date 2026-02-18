import 'package:flutter/material.dart';

import '../services/api_service.dart';
import '../theme.dart';
import 'notifications_screen.dart';
import 'tenants_list_screen.dart';

class DashboardScreen extends StatefulWidget {
  static const String routeName = '/dashboard';

  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final _api = ApiService();
  Map<String, dynamic>? _summary;
  bool _loading = true;
  List<dynamic> _activity = [];

  @override
  void initState() {
    super.initState();
    _loadSummary();
  }

  Future<void> _loadSummary() async {
    try {
      final data = await _api.fetchDashboardSummary();
      final activity = await _api.fetchRecentActivity();
      if (!mounted) return;
      setState(() {
        _summary = data;
        _activity = activity;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: AppBar(
        title: const Text('Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () async {
              final queryController = TextEditingController();
              final query = await showDialog<String>(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Search tenants'),
                  content: TextField(
                    controller: queryController,
                    decoration: const InputDecoration(
                      hintText: 'Enter tenant name',
                    ),
                    autofocus: true,
                    textInputAction: TextInputAction.search,
                    onSubmitted: (value) => Navigator.of(context).pop(value),
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(null),
                      child: const Text('Cancel'),
                    ),
                    TextButton(
                      onPressed: () => Navigator.of(context)
                          .pop(queryController.text.trim()),
                      child: const Text('Search'),
                    ),
                  ],
                ),
              );

              if (query != null && query.isNotEmpty && mounted) {
                // ignore: use_build_context_synchronously
                await Navigator.of(context).pushNamed(
                  TenantsListScreen.routeName,
                  arguments: query,
                );
                _loadSummary();
              }
            },
          ),
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () {
              Navigator.of(context).pushNamed(NotificationsScreen.routeName);
            },
          ),
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'profile') {
                Navigator.of(context).pushNamed('/profile');
              }
            },
            itemBuilder: (context) => const [
              PopupMenuItem(
                value: 'profile',
                child: Text('Profile'),
              ),
            ],
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Welcome back, Manager',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 16),
              if (_loading)
                const Center(
                  child: CircularProgressIndicator(),
                )
              else ...[
                Row(
                  children: [
                    Expanded(
                      child: _StatCard(
                        label: 'Total Tenants',
                        value: '${_summary?['totalTenants'] ?? 0}',
                        icon: Icons.groups_2_outlined,
                        color: AppColors.accentGold,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _StatCard(
                        label: 'Active Contracts',
                        value: '${_summary?['activeContracts'] ?? 0}',
                        icon: Icons.verified_user_outlined,
                        color: Colors.green.shade500,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _StatCard(
                        label: 'Expiring Soon',
                        value: '${_summary?['expiringContracts'] ?? 0}',
                        icon: Icons.timer_outlined,
                        color: Colors.orange.shade400,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _StatCard(
                        label: 'Expired',
                        value: '${_summary?['expiredContracts'] ?? 0}',
                        icon: Icons.warning_amber_rounded,
                        color: Colors.redAccent,
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 24),
              const Text(
                'Quick Actions',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  _QuickActionChip(
                    icon: Icons.list_alt_outlined,
                    label: 'View Tenants',
                    onTap: () async {
                      final changed = await Navigator.of(context)
                          .pushNamed(TenantsListScreen.routeName);
                      if (changed == true && mounted) {
                        _loadSummary();
                      }
                    },
                  ),
                  _QuickActionChip(
                    icon: Icons.notifications_active_outlined,
                    label: 'Notifications',
                    onTap: () => Navigator.of(context)
                        .pushNamed(NotificationsScreen.routeName),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              const Text(
                'Recent Activity',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: _activity.isEmpty
                    ? const Center(
                        child: Text(
                          'No recent activity yet.',
                          style: TextStyle(
                            fontSize: 13,
                            color: Color(0xFF64748B),
                          ),
                        ),
                      )
                    : ListView.separated(
                        itemCount: _activity.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final item = _activity[index] as Map<String, dynamic>;
                          final type = (item['type'] as String?) ?? 'info';
                          IconData icon;
                          Color color;
                          if (type.startsWith('tenant_')) {
                            icon = Icons.person_outline;
                            color = AppColors.primary;
                          } else if (type.startsWith('contract_')) {
                            icon = Icons.description_outlined;
                            color = Colors.orange.shade600;
                          } else {
                            icon = Icons.info_outline;
                            color = Colors.blueGrey;
                          }
                          return Card(
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                              side: BorderSide(
                                color: Colors.grey.shade200,
                              ),
                            ),
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: color.withValues(alpha: 0.1),
                                child: Icon(
                                  icon,
                                  color: color,
                                ),
                              ),
                              title: Text(
                                item['description']?.toString() ?? '',
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.primary,
                                ),
                              ),
                              subtitle: Text(
                                item['created_at']?.toString() ?? '',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF64748B),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(
            color: Color(0x11000000),
            blurRadius: 10,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 11,
                  color: Color(0xFF64748B),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _QuickActionChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _QuickActionChip({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(999),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 18, color: AppColors.primary),
            const SizedBox(width: 6),
            Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: AppColors.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
