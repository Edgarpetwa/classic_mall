import 'package:flutter/material.dart';

import '../theme.dart';

class TenantDetailsScreen extends StatelessWidget {
  static const String routeName = '/tenant-details';

  const TenantDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final tenantName =
        (ModalRoute.of(context)?.settings.arguments as String?) ?? 'Tenant';

    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: AppBar(
        title: Text(tenantName),
      ),
      body: SingleChildScrollView(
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
                          const Text(
                            'Fashion & Accessories',
                            style: TextStyle(
                              fontSize: 13,
                              color: Color(0xFF64748B),
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Row(
                            children: [
                              Icon(Icons.phone,
                                  size: 14, color: Color(0xFF94A3B8)),
                              SizedBox(width: 4),
                              Text(
                                '+234 800 000 0000',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF64748B),
                                ),
                              ),
                              SizedBox(width: 12),
                              Icon(Icons.mail_outline,
                                  size: 14, color: Color(0xFF94A3B8)),
                              SizedBox(width: 4),
                              Text(
                                'tenant@classicmall.com',
                                style: TextStyle(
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
                    const _InfoRow(
                      label: 'Unit',
                      value: 'B-203 (Ground Floor)',
                    ),
                    const _InfoRow(
                      label: 'Contract Start',
                      value: '01 Sep 2023',
                    ),
                    const _InfoRow(
                      label: 'Contract End',
                      value: '31 Aug 2024',
                    ),
                    _InfoRow(
                      label: 'Status',
                      value: 'Expiring in 14 days',
                      valueColor: Colors.orange.shade400,
                    ),
                    const _InfoRow(
                      label: 'Monthly Rent',
                      value: '₦ 1,200,000',
                    ),
                    _InfoRow(
                      label: 'Outstanding',
                      value: '₦ 0.00',
                      valueColor: Colors.green.shade600,
                    ),
                  ],
                ),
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
                children: List.generate(3, (index) {
                  return ListTile(
                    leading: const Icon(
                      Icons.payment_outlined,
                      color: AppColors.primary,
                    ),
                    title: const Text(
                      '₦ 1,200,000',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary,
                      ),
                    ),
                    subtitle: const Text(
                      'Rent for July 2024',
                      style: TextStyle(
                        fontSize: 12,
                        color: Color(0xFF64748B),
                      ),
                    ),
                    trailing: Text(
                      '0${index + 1} Jul',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF94A3B8),
                      ),
                    ),
                  );
                }),
              ),
            ),
          ],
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
