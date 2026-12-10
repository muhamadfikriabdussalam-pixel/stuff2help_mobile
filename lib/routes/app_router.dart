import 'package:go_router/go_router.dart';

import '../features/auth/screens/login_screen.dart';
import '../features/auth/screens/register_screen.dart';
import '../features/auth/screens/splash_screen.dart';
import '../features/auth/screens/choose_role_screen.dart'; // ✅ tambahkan
import '../features/admin/screens/admin_verify_users_screen.dart';
import '../features/barang/screens/barang_list_screen.dart';
import '../features/dashboard/screens/dashboard_admin_screen.dart';
import '../features/dashboard/screens/dashboard_donatur_screen.dart';
import '../features/dashboard/screens/dashboard_driver_screen.dart';
import '../features/dashboard/screens/dashboard_penerima_screen.dart';
import '../features/dashboard/screens/laporan_aktivitas_screen.dart';
import '../features/permintaan/screens/permintaan_list_screen.dart';
import '../features/permintaan/screens/permintaan_form_screen.dart';
import '../features/matching/screens/matching_list_screen.dart';
import '../features/distribusi/screens/distribusi_list_screen.dart';
import '../features/tracking/screens/driver_delivery_screen.dart';
import '../features/bukti/screens/upload_bukti_screen.dart';
import '../features/qr/screens/qr_scanner_screen.dart';
import '../features/rating/screens/rating_form_screen.dart';
import '../features/point/screens/riwayat_poin_screen.dart';
import '../features/voucher/screens/voucher_list_screen.dart';
import '../features/voucher/screens/admin_voucher_list_screen.dart';
import '../features/voucher/screens/riwayat_voucher_screen.dart';
import '../features/notification/screens/notification_screen.dart';
import '../features/profile/screens/profile_screen.dart';
import '../core/widgets/main_shell.dart';
import '../features/dashboard/screens/panduan_penerima_screen.dart';
import '../models/user_model.dart'; // ✅ tambahkan

final appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    // Auth routes
    GoRoute(path: '/', builder: (context, state) => const SplashScreen()),
    GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
    GoRoute(
      path: '/register',
      builder: (context, state) => const RegisterScreen(),
    ),
    // ✅ Route baru: Pilih Role (setelah login Google)
    GoRoute(
      path: '/choose-role',
      builder: (context, state) {
        final user = state.extra;
        if (user is! UserModel) {
          return const LoginScreen();
        }
        return ChooseRoleScreen(user: user);
      },
    ),

    // Main Shell
    ShellRoute(
      builder: (context, state, child) {
        return MainShell(child: child);
      },
      routes: [
        GoRoute(
          path: '/admin',
          builder: (context, state) => const DashboardAdminScreen(),
        ),
        GoRoute(
          path: '/admin-verify-users',
          builder: (context, state) => const AdminVerifyUsersScreen(),
        ),
        GoRoute(
          path: '/donatur',
          builder: (context, state) => const DashboardDonaturScreen(),
        ),
        GoRoute(
          path: '/driver',
          builder: (context, state) => const DashboardDriverScreen(),
        ),
        GoRoute(
          path: '/penerima',
          builder: (context, state) => const DashboardPenerimaScreen(),
        ),
        GoRoute(
          path: '/barang',
          builder: (context, state) => const BarangListScreen(),
        ),
        GoRoute(
          path: '/permintaan',
          builder: (context, state) => const PermintaanListScreen(),
        ),
        GoRoute(
          path: '/permintaan-form',
          builder: (context, state) => const PermintaanFormScreen(),
        ),
        GoRoute(
          path: '/panduan-penerima',
          builder: (context, state) => const PanduanPenerimaScreen(),
        ),
        GoRoute(
          path: '/distribusi',
          builder: (context, state) => const DistribusiListScreen(),
        ),
        GoRoute(
          path: '/matching',
          builder: (context, state) => const MatchingListScreen(),
        ),
        GoRoute(
          path: '/voucher',
          builder: (context, state) => const VoucherListScreen(),
        ),
        GoRoute(
          path: '/admin-voucher',
          builder: (context, state) => const AdminVoucherListScreen(),
        ),
        GoRoute(
          path: '/tracking',
          builder: (context, state) => const DriverDeliveryScreen(),
        ),
        GoRoute(
          path: '/driver-delivery',
          builder: (context, state) => const DriverDeliveryScreen(),
        ),
        GoRoute(
          path: '/profile',
          builder: (context, state) => const ProfileScreen(),
        ),
        GoRoute(
          path: '/laporan-aktivitas',
          builder: (context, state) => const LaporanAktivitasScreen(),
        ),
        GoRoute(
          path: '/poin',
          builder: (context, state) => const RiwayatPoinScreen(),
        ),
        GoRoute(
          path: '/voucher-saya',
          builder: (context, state) => const RiwayatVoucherScreen(),
        ),
        GoRoute(
          path: '/notifications',
          builder: (context, state) => const NotificationScreen(),
        ),
        GoRoute(
          path: '/upload-bukti/:id',
          builder: (context, state) {
            final id = int.parse(state.pathParameters['id']!);
            return UploadBuktiScreen(distribusiId: id);
          },
        ),
        GoRoute(
          path: '/scan-qr',
          builder: (context, state) => const QrScannerScreen(),
        ),
        GoRoute(
          path: '/rating/:id',
          builder: (context, state) {
            final id = int.parse(state.pathParameters['id']!);
            return RatingFormScreen(distribusiId: id);
          },
        ),
      ],
    ),
  ],
);
