import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/widgets/app_empty.dart';
import '../../../core/widgets/app_error.dart';
import '../../../core/widgets/app_loading.dart';
import '../../../core/widgets/custom_app_bar.dart';
import '../models/notification_model.dart';
import '../providers/notification_provider.dart';
import '../../auth/providers/auth_provider.dart';
import '../../distribusi/screens/distribusi_detail_screen.dart';

class NotificationScreen extends ConsumerStatefulWidget {
  const NotificationScreen({super.key});

  @override
  ConsumerState<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends ConsumerState<NotificationScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  static const _primaryGreen = Color(0xFF14532D);
  static const _accentGreenBg = Color(0xFFE8F5E9);

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final async = ref.watch(notificationListProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFB),
      appBar: const CustomAppBar(title: 'Pusat Notifikasi'),
      body: Column(
        children: [
          // --- TAB BAR MODERN ---
          Container(
            color: Colors.white,
            child: TabBar(
              controller: _tabController,
              indicatorColor: _primaryGreen,
              indicatorWeight: 3,
              labelColor: _primaryGreen,
              unselectedLabelColor: Colors.grey.shade500,
              labelStyle: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.bold,
              ),
              unselectedLabelStyle: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
              tabs: const [
                Tab(text: 'Semua Berita'),
                Tab(text: 'Belum Dibaca'),
              ],
            ),
          ),
          // --- LIST CONTENT ---
          Expanded(
            child: async.when(
              loading: () => const AppLoading(),
              error: (e, st) => AppError(
                message: e.toString(),
                onRetry: () => ref.invalidate(notificationListProvider),
              ),
              data: (items) {
                // Filter berdasarkan user yang sedang login
                final currentUserId = authState.user?.id;
                // Jika user belum login, tampilkan kosong
                if (currentUserId == null) {
                  return const AppEmpty(
                    message: 'Silakan login untuk melihat notifikasi.',
                  );
                }

                final filteredItems = items.where((item) {
                  return item.userId == currentUserId;
                }).toList();

                if (filteredItems.isEmpty) {
                  return const AppEmpty(
                    message: 'Kotak masuk Anda bersih dari notifikasi.',
                  );
                }

                return TabBarView(
                  controller: _tabController,
                  children: [
                    // Tab Semua
                    _buildNotificationList(context, filteredItems),
                    // Tab Belum Dibaca
                    _buildNotificationList(
                      context,
                      filteredItems.where((e) => !e.dibaca).toList(),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationList(
    BuildContext context,
    List<NotificationModel> items,
  ) {
    if (items.isEmpty) {
      return const AppEmpty(
        message: 'Tidak ada notifikasi dalam kategori ini.',
      );
    }

    return RefreshIndicator(
      color: _primaryGreen,
      onRefresh: () async {
        ref.invalidate(notificationListProvider);
        ref.invalidate(notificationUnreadCountProvider);
      },
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(vertical: 8),
        itemCount: items.length,
        itemBuilder: (context, index) {
          final item = items[index];
          return _buildModernNotificationRow(context, item);
        },
      ),
    );
  }

  Widget _buildModernNotificationRow(
    BuildContext context,
    NotificationModel item,
  ) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: item.dibaca ? Colors.white : _accentGreenBg.withAlpha(120),
        border: Border(
          bottom: BorderSide(color: Colors.grey.shade100, width: 1),
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () async {
            if (!item.dibaca) {
              try {
                await ref.read(notificationActionProvider).markAsRead(item.id);
                // Refresh setelah mark as read
                ref.invalidate(notificationListProvider);
                ref.invalidate(notificationUnreadCountProvider);
              } catch (_) {}
            }

            if (!context.mounted) return;
            final titleLower = item.judul.toLowerCase();
            final idMatch = RegExp(r'#(\d+)').firstMatch(item.pesan);
            if (titleLower.contains('reward poin')) {
              context.push('/poin');
            } else if (titleLower.contains('distribusi') ||
                titleLower.contains('pengiriman') ||
                titleLower.contains('verifikasi qr')) {
              if (idMatch != null) {
                final distId = int.tryParse(idMatch.group(1)!);
                if (distId != null) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          DistribusiDetailScreen(distribusiId: distId),
                    ),
                  );
                  return;
                }
              }
              context.push('/distribusi');
            }
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Icon
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: item.dibaca ? Colors.grey.shade100 : _accentGreenBg,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    item.dibaca
                        ? Icons.notifications_none_rounded
                        : Icons.notifications_active_rounded,
                    color: item.dibaca ? Colors.grey.shade500 : _primaryGreen,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 14),

                // Content
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              item.judul,
                              style: GoogleFonts.poppins(
                                fontSize: 13.5,
                                fontWeight: item.dibaca
                                    ? FontWeight.w500
                                    : FontWeight.bold,
                                color: const Color(0xFF1E293B),
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            item.formattedDate,
                            style: GoogleFonts.poppins(
                              fontSize: 10,
                              color: Colors.grey.shade500,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        item.pesan,
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: item.dibaca
                              ? Colors.grey.shade600
                              : const Color(0xFF334155),
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),

                // Dot indicator / Check icon
                if (!item.dibaca)
                  Padding(
                    padding: const EdgeInsets.only(left: 10, top: 4),
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: Colors.orangeAccent,
                        shape: BoxShape.circle,
                      ),
                    ),
                  )
                else
                  Padding(
                    padding: const EdgeInsets.only(left: 10),
                    child: Icon(
                      Icons.check_circle_outline_rounded,
                      size: 14,
                      color: Colors.grey.shade300,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
