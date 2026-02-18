import 'package:flutter/material.dart';

import '../services/api_service.dart';
import '../theme.dart';

class TenantDetailsScreen extends StatefulWidget {
  static const String routeName = '/tenant-details';

  const TenantDetailsScreen({super.key});

  @override
  State<TenantDetailsScreen> createState() => _TenantDetailsScreenState();
}

class _TenantDetailsScreenState extends State<TenantDetailsScreen> {
  final _api = ApiService();
  Map<String, dynamic>? _tenant;
  List<dynamic> _payments = [];
  bool _loading = true;
  bool _changed = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final id = ModalRoute.of(context)?.settings.arguments as int?;
    if (id != null && _loading) {
      _loadDetails(id);
    }
  }

  Future<void> _loadDetails(int id) async {
    try {
      final data = await _api.fetchTenantDetails(id);
      if (!mounted) return;
      setState(() {
        _tenant = data['tenant'] as Map<String, dynamic>;
        _payments = (data['payments'] as List<dynamic>?) ?? [];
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
    final tenantName = _tenant?['name']?.toString() ?? 'Tenant';

    // ignore: deprecated_member_use
    return WillPopScope(
      onWillPop: () async {
        Navigator.of(context).pop(_changed);
        return false;
      },
      child: Scaffold(
        backgroundColor: AppColors.backgroundLight,
        appBar: AppBar(
          title: Text(tenantName),
        ),
        body: _loading
            ? const Center(child: CircularProgressIndicator())
            : SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Card(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 28,
                              backgroundColor:
                                  AppColors.primary.withValues(alpha: 0.12),
                              child: const Icon(
                                Icons.storefront_outlined,
                                color: AppColors.primary,
                                size: 28,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    tenantName,
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    _tenant?['category']?.toString() ?? '-',
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: Color(0xFF64748B),
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    children: [
                                      const Icon(Icons.phone,
                                          size: 14, color: Color(0xFF94A3B8)),
                                      const SizedBox(width: 4),
                                      Text(
                                        _tenant?['phone']?.toString() ?? '-',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: Color(0xFF64748B),
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      const Icon(Icons.mail_outline,
                                          size: 14, color: Color(0xFF94A3B8)),
                                      const SizedBox(width: 4),
                                      Text(
                                        _tenant?['email']?.toString() ?? '-',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: Color(0xFF64748B),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Contract Overview',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Card(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          children: [
                            _InfoRow(
                              label: 'Unit',
                              value: _tenant?['unit']?.toString() ?? '-',
                            ),
                            _InfoRow(
                              label: 'Contract Start',
                              value: _tenant?['start_date']?.toString() ?? '-',
                            ),
                            _InfoRow(
                              label: 'Contract End',
                              value: _tenant?['end_date']?.toString() ?? '-',
                            ),
                            _InfoRow(
                              label: 'Status',
                              value: _tenant?['status']?.toString() ?? '-',
                              valueColor: _tenant?['status'] == 'expiring'
                                  ? Colors.orange.shade400
                                  : _tenant?['status'] == 'overdue'
                                      ? Colors.redAccent
                                      : Colors.green.shade600,
                            ),
                            _InfoRow(
                              label: 'Monthly Rent',
                              value: _tenant?['rent_amount']?.toString() ?? '-',
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerRight,
                      child: ElevatedButton.icon(
                        onPressed: _tenant?['contract_id'] == null
                            ? null
                            : () async {
                                final currentEnd =
                                    _tenant?['end_date']?.toString();
                                final picked = await showDatePicker(
                                  context: context,
                                  initialDate:
                                      DateTime.tryParse(currentEnd ?? '') ??
                                          DateTime.now(),
                                  firstDate: DateTime.now(),
                                  lastDate: DateTime.now()
                                      .add(const Duration(days: 365 * 3)),
                                );
                                if (picked == null) return;

                                final formatted =
                                    '${picked.year.toString().padLeft(4, '0')}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';

                                try {
                                  await _api.renewContract(
                                    contractId: _tenant?['contract_id'] as int,
                                    newEndDate: formatted,
                                  );
                                  if (!mounted) return;
                                  _changed = true;
                                  // ignore: use_build_context_synchronously
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content:
                                          Text('Contract renewed successfully'),
                                    ),
                                  );
                                  _loadDetails(_tenant?['id'] as int);
                                } catch (_) {
                                  if (!mounted) return;
                                  // ignore: use_build_context_synchronously
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Failed to renew contract'),
                                    ),
                                  );
                                }
                              },
                        icon:
                            const Icon(Icons.edit_calendar_outlined, size: 18),
                        label: const Text('Renew contract'),
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Recent Payments',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Card(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Column(
                        children: _payments.map((p) {
                          final payment = p as Map<String, dynamic>;
                          return ListTile(
                            leading: const Icon(
                              Icons.payment_outlined,
                              color: AppColors.primary,
                            ),
                            title: Text(
                              '${payment['amount'] ?? ''}',
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: AppColors.primary,
                              ),
                            ),
                            subtitle: Text(
                              payment['description']?.toString() ?? '',
                              style: const TextStyle(
                                fontSize: 12,
                                color: Color(0xFF64748B),
                              ),
                            ),
                            trailing: Text(
                              payment['paid_on']?.toString() ?? '',
                              style: const TextStyle(
                                fontSize: 12,
                                color: Color(0xFF94A3B8),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;

  const _InfoRow({
    required this.label,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              color: Color(0xFF64748B),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: valueColor ?? AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }
}
