import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../../../core/theme/app_colors.dart';
import '../../cubits/notifications/notifications_cubit.dart';
import '../../../data/models/notification_model.dart';
import '../../widgets/app_widgets.dart';

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  @override
  void initState() {
    super.initState();
    // إضافة دعم العربية للـ timeago
    timeago.setLocaleMessages('ar', timeago.ArMessages());
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<NotificationsCubit>().loadNotifications();
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: BlocBuilder<NotificationsCubit, NotificationsState>(
          builder: (_, state) {
            final count = state is NotificationsLoaded ? state.unreadCount : 0;
            return Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'الإشعارات',
                  style: GoogleFonts.cairo(fontWeight: FontWeight.w700),
                ),
                if (count > 0) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.error,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '$count',
                      style: GoogleFonts.cairo(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ],
            );
          },
        ),
        actions: [
          // زر قراءة الكل
          BlocBuilder<NotificationsCubit, NotificationsState>(
            builder: (ctx, state) {
              if (state is! NotificationsLoaded || state.unreadCount == 0) {
                return const SizedBox.shrink();
              }
              return TextButton(
                onPressed: () => ctx.read<NotificationsCubit>().markAllAsRead(),
                child: Text(
                  'قراءة الكل',
                  style: GoogleFonts.cairo(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              );
            },
          ),
          // زر تحديث
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () => context
                .read<NotificationsCubit>()
                .loadNotifications(refresh: true),
          ),
        ],
      ),
      body: BlocBuilder<NotificationsCubit, NotificationsState>(
        builder: (context, state) {
          // ── Loading ──
          if (state is NotificationsLoading) {
            return ListView(
              padding: const EdgeInsets.all(16),
              children: const [
                ShimmerCard(height: 85),
                ShimmerCard(height: 85),
                ShimmerCard(height: 85),
                ShimmerCard(height: 85),
                ShimmerCard(height: 85),
              ],
            );
          }

          // ── Error ──
          if (state is NotificationsError) {
            return AppErrorWidget(
              message: state.message,
              onRetry: () => context
                  .read<NotificationsCubit>()
                  .loadNotifications(refresh: true),
            );
          }

          // ── Empty ──
          if (state is! NotificationsLoaded || state.notifications.isEmpty) {
            return const EmptyState(
              icon: Icons.notifications_none_rounded,
              title: 'لا توجد إشعارات',
              subtitle: 'ستظهر الإشعارات الجديدة هنا',
            );
          }

          // ── Loaded ──
          return RefreshIndicator(
            color: AppColors.primary,
            onRefresh: () => context
                .read<NotificationsCubit>()
                .loadNotifications(refresh: true),
            child: Column(
              children: [
                // Stats Bar
                _NotifStatsBar(
                  total: state.notifications.length,
                  unread: state.unreadCount,
                ),
                // List
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 80),
                    itemCount: state.notifications.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (ctx, i) {
                      final notif = state.notifications[i];
                      return _NotificationCard(
                        notification: notif,
                        onRead: () =>
                            ctx.read<NotificationsCubit>().markAsRead(notif.id),
                        onDelete: () => ctx
                            .read<NotificationsCubit>()
                            .deleteNotification(notif.id),
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

// ══════════════════════════════════════
//  Stats Bar
// ══════════════════════════════════════
class _NotifStatsBar extends StatelessWidget {
  final int total;
  final int unread;

  const _NotifStatsBar({required this.total, required this.unread});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      color: isDark ? AppColors.surfaceDark : AppColors.primaryLight,
      child: Row(
        children: [
          _StatChip(label: 'الكل', count: total, color: AppColors.primary),
          const SizedBox(width: 12),
          _StatChip(label: 'غير مقروء', count: unread, color: AppColors.error),
          const SizedBox(width: 12),
          _StatChip(
            label: 'مقروء',
            count: total - unread,
            color: AppColors.success,
          ),
        ],
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  final String label;
  final int count;
  final Color color;

  const _StatChip({
    required this.label,
    required this.count,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        '$label: $count',
        style: GoogleFonts.cairo(
          color: color,
          fontWeight: FontWeight.w700,
          fontSize: 12,
        ),
      ),
    );
  }
}

// ══════════════════════════════════════
//  Notification Card
// ══════════════════════════════════════
class _NotificationCard extends StatelessWidget {
  final NotificationModel notification;
  final VoidCallback onRead;
  final VoidCallback onDelete;

  const _NotificationCard({
    required this.notification,
    required this.onRead,
    required this.onDelete,
  });

  Color _typeColor() {
    switch (notification.type) {
      case 'attendance':
        return AppColors.warning;
      case 'exam':
        return AppColors.primary;
      case 'grade':
        return AppColors.success;
      case 'material':
        return AppColors.secondary;
      default:
        return AppColors.info;
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _typeColor();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final bgColor = notification.isRead
        ? Theme.of(context).cardColor
        : color.withOpacity(0.06);

    return Slidable(
      endActionPane: ActionPane(
        motion: const DrawerMotion(),
        extentRatio: 0.45,
        children: [
          // زر قراءة
          if (!notification.isRead)
            SlidableAction(
              onPressed: (_) => onRead(),
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              icon: Icons.done_all_rounded,
              label: 'قراءة',
              borderRadius: const BorderRadius.horizontal(
                left: Radius.circular(12),
              ),
            ),
          // زر حذف
          SlidableAction(
            onPressed: (_) => onDelete(),
            backgroundColor: AppColors.error,
            foregroundColor: Colors.white,
            icon: Icons.delete_rounded,
            label: 'حذف',
            borderRadius: notification.isRead
                ? const BorderRadius.horizontal(left: Radius.circular(12))
                : BorderRadius.zero,
          ),
        ],
      ),
      child: GestureDetector(
        onTap: notification.isRead ? null : onRead,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: notification.isRead
                  ? (isDark ? AppColors.borderDark : AppColors.borderLight)
                  : color.withOpacity(0.3),
              width: notification.isRead ? 1 : 1.5,
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Icon Box
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: Text(
                    notification.icon,
                    style: const TextStyle(fontSize: 22),
                  ),
                ),
              ),

              const SizedBox(width: 12),

              // Content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            notification.title,
                            style: GoogleFonts.cairo(
                              fontWeight: notification.isRead
                                  ? FontWeight.w500
                                  : FontWeight.w700,
                              fontSize: 14,
                            ),
                          ),
                        ),
                        // Unread dot
                        if (!notification.isRead) ...[
                          const SizedBox(width: 6),
                          Container(
                            width: 9,
                            height: 9,
                            margin: const EdgeInsets.only(top: 4),
                            decoration: BoxDecoration(
                              color: color,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      notification.body,
                      style: GoogleFonts.cairo(
                        color: isDark
                            ? AppColors.textSecondDark
                            : AppColors.textSecondLight,
                        fontSize: 13,
                        height: 1.4,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        // Type Badge
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: color.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            _typeLabel(notification.type),
                            style: GoogleFonts.cairo(
                              color: color,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        // Time ago
                        Text(
                          timeago.format(notification.createdAt, locale: 'ar'),
                          style: GoogleFonts.cairo(
                            color: isDark
                                ? AppColors.textSecondDark.withOpacity(0.6)
                                : AppColors.textSecondLight.withOpacity(0.6),
                            fontSize: 11,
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
    );
  }

  String _typeLabel(String type) {
    switch (type) {
      case 'attendance':
        return 'حضور';
      case 'exam':
        return 'امتحان';
      case 'grade':
        return 'درجة';
      case 'material':
        return 'مادة تعليمية';
      default:
        return 'عام';
    }
  }
}
