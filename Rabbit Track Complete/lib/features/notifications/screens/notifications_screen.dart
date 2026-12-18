import '../../../widgets/journal_app_bar.dart';
import 'package:animate_do/animate_do.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/app_utils.dart';
import '../../../models/sale_model.dart';
import '../../../providers/farm_providers.dart';
import '../../../widgets/common_widgets.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  IconData _iconFor(NotificationType t) {
    switch (t) {
      case NotificationType.vaccination:
        return Icons.vaccines_outlined;
      case NotificationType.kindling:
        return Icons.child_care_outlined;
      case NotificationType.lowInventory:
        return Icons.inventory_2_outlined;
      case NotificationType.medicineExpiry:
        return Icons.medication_outlined;
      case NotificationType.breeding:
        return Icons.favorite_outline;
      case NotificationType.healthFollowup:
        return Icons.medical_services_outlined;
      case NotificationType.sale:
        return Icons.sell_outlined;
      case NotificationType.general:
        return Icons.notifications_outlined;
    }
  }

  Color _colorFor(NotificationType t) {
    switch (t) {
      case NotificationType.vaccination:
        return AppColors.info;
      case NotificationType.kindling:
      case NotificationType.breeding:
        return AppColors.statusPregnant;
      case NotificationType.lowInventory:
      case NotificationType.medicineExpiry:
        return AppColors.warning;
      case NotificationType.healthFollowup:
        return AppColors.error;
      case NotificationType.sale:
        return AppColors.success;
      case NotificationType.general:
        return AppColors.primary;
    }
  }

  String? _routeFor(NotificationType t) {
    switch (t) {
      case NotificationType.vaccination:
        return '/vaccination';
      case NotificationType.kindling:
        return '/kindling';
      case NotificationType.lowInventory:
      case NotificationType.medicineExpiry:
        return '/inventory';
      case NotificationType.breeding:
        return '/breeding';
      case NotificationType.healthFollowup:
        return '/health';
      case NotificationType.sale:
        return '/sales';
      case NotificationType.general:
        return null;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifsAsync = ref.watch(notificationsStreamProvider);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: journalAppBar(section: 'INBOX', subtitle: 'Farm reminders and recent updates.', 
        title: const Text('Farm Notifications'),
        actions: [
          TextButton.icon(
            onPressed: () async {
              await ref
                  .read(notificationNotifierProvider.notifier)
                  .markAllAsRead();
              if (context.mounted) {
                showSuccessSnackbar(context, 'All notifications marked read.');
              }
            },
            icon: const Icon(Icons.done_all, size: 18),
            label: const Text('Mark all read'),
          ),
        ],
      ),
      body: notifsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error loading notifications: $e')),
        data: (items) {
          if (items.isEmpty) {
            return const EmptyState(
              icon: Icons.notifications_none_rounded,
              title: 'All caught up!',
              subtitle:
                  'Upcoming vaccination reminders, low stock warnings and kindling alerts will appear here.',
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
            itemCount: items.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, i) {
              final n = items[i];
              final color = _colorFor(n.type);
              final route = _routeFor(n.type);

              return FadeInUp(
                delay: Duration(milliseconds: (i % 6) * 40),
                duration: const Duration(milliseconds: 320),
                child: Dismissible(
                  key: ValueKey(n.id),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 20),
                    decoration: BoxDecoration(
                      color: AppColors.error,
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                    ),
                    child: const Icon(Icons.delete_outline, color: Colors.white),
                  ),
                  onDismissed: (_) => ref
                      .read(notificationNotifierProvider.notifier)
                      .deleteNotification(n.id),
                  child: Card(
                    color: n.isRead
                        ? Theme.of(context).cardColor
                        : color.withValues(alpha: 0.06),
                    child: ListTile(
                      contentPadding: const EdgeInsets.all(14),
                      leading: CircleAvatar(
                        backgroundColor: color.withValues(alpha: 0.14),
                        child: Icon(_iconFor(n.type), color: color),
                      ),
                      title: Row(
                        children: [
                          Expanded(
                            child: Text(
                              n.title,
                              style: AppTextStyles.titleLarge.copyWith(
                                fontWeight:
                                    n.isRead ? FontWeight.w500 : FontWeight.w700,
                              ),
                            ),
                          ),
                          if (!n.isRead)
                            Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                color: color,
                                shape: BoxShape.circle,
                              ),
                            ),
                        ],
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 4),
                          Text(n.body, style: AppTextStyles.bodyMedium),
                          const SizedBox(height: 6),
                          Text(
                            '${n.type.displayName} • ${AppUtils.timeAgo(n.createdAt)}',
                            style: AppTextStyles.bodySmall,
                          ),
                        ],
                      ),
                      onTap: () async {
                        if (!n.isRead) {
                          await ref
                              .read(notificationNotifierProvider.notifier)
                              .markAsRead(n.id);
                        }
                        if (route != null && context.mounted) {
                          context.go(route);
                        }
                      },
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
