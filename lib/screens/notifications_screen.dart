import 'package:flutter/material.dart';

import '../theme.dart';

class NotificationsScreen extends StatelessWidget {
  static const String routeName = '/notifications';

  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: AppBar(title: const Text('Notifications')),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: 10,
        separatorBuilder: (context, index) => const SizedBox(height: 8),
        itemBuilder: (context, index) {
          final isCritical = index % 3 == 0;
          final isInfo = index % 3 == 1;

          IconData icon;
          Color iconColor;
          String title;

          if (isCritical) {
            icon = Icons.warning_amber_rounded;
            iconColor = Colors.redAccent;
            title = 'Contract overdue';
          } else if (isInfo) {
            icon = Icons.info_outline;
            iconColor = AppColors.primary;
            title = 'Tenant update';
          } else {
            icon = Icons.notifications_active_outlined;
            iconColor = Colors.orange.shade500;
            title = 'Contract expiring soon';
          }

          return Card(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
              side: BorderSide(color: Colors.grey.shade200),
            ),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: iconColor.withValues(alpha: 0.12),
                child: Icon(icon, color: iconColor, size: 20),
              ),
              title: Text(
                title,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),
              subtitle: const Text(
                'Classic Couture • Unit B-203',
                style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
              ),
              trailing: const Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '2h ago',
                    style: TextStyle(fontSize: 11, color: Color(0xFF94A3B8)),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
