import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'app_bottom_nav.dart';
import '../../features/auth/providers/auth_provider.dart';

class MainShell extends ConsumerStatefulWidget {
  final Widget child;
  const MainShell({super.key, required this.child});

  @override
  ConsumerState<MainShell> createState() => _MainShellState();
}

class _MainShellState extends ConsumerState<MainShell> {
  bool _checkedAuth = false;
  bool _redirectingToLogin = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await ref.read(authProvider.notifier).loadUser();
      if (mounted) {
        setState(() => _checkedAuth = true);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final user = authState.user;

    if (authState.isLoading || (!_checkedAuth && user == null)) {
      return const Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text('Memuat data pengguna...'),
            ],
          ),
        ),
      );
    }

    if (user == null) {
      if (!_redirectingToLogin) {
        _redirectingToLogin = true;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) context.go('/login');
        });
      }
      return const Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text('Mengalihkan ke halaman login...'),
            ],
          ),
        ),
      );
    }

    List<Map<String, dynamic>> items = [];

    if (user.role == 'Admin') {
      items = [
        {'label': 'Home', 'icon': Icons.home_rounded, 'route': '/admin'},
        {
          'label': 'Distribusi',
          'icon': Icons.local_shipping_rounded,
          'route': '/distribusi',
        },
        {
          'label': 'Matching',
          'icon': Icons.swap_horiz_rounded,
          'route': '/matching',
        },
        {
          'label': 'Voucher',
          'icon': Icons.card_giftcard_rounded,
          'route': '/admin-voucher',
        },
        {'label': 'Profil', 'icon': Icons.person_rounded, 'route': '/profile'},
      ];
    } else if (user.role == 'Donatur') {
      items = [
        {'label': 'Home', 'icon': Icons.home_rounded, 'route': '/donatur'},
        {
          'label': 'Barang',
          'icon': Icons.inventory_2_rounded,
          'route': '/barang',
        },
        {
          'label': 'Voucher',
          'icon': Icons.card_giftcard_rounded,
          'route': '/voucher',
        },
        {'label': 'Profil', 'icon': Icons.person_rounded, 'route': '/profile'},
      ];
    } else if (user.role == 'Driver') {
      items = [
        {'label': 'Home', 'icon': Icons.home_rounded, 'route': '/driver'},
        {
          'label': 'Pengiriman',
          'icon': Icons.local_shipping_rounded,
          'route': '/tracking',
        },
        {'label': 'Profil', 'icon': Icons.person_rounded, 'route': '/profile'},
      ];
    } else if (user.role == 'Penerima') {
      items = [
        {'label': 'Home', 'icon': Icons.home_rounded, 'route': '/penerima'},
        {
          'label': 'Permintaan',
          'icon': Icons.list_alt_rounded,
          'route': '/permintaan',
        },
        {
          'label': 'Distribusi',
          'icon': Icons.local_shipping_rounded,
          'route': '/distribusi',
        },
        {'label': 'Profil', 'icon': Icons.person_rounded, 'route': '/profile'},
      ];
    }

    if (items.isEmpty) {
      return const Scaffold(body: Center(child: Text('Role tidak dikenali')));
    }

    final currentPath = GoRouterState.of(context).uri.path;

    int currentIndex = items.indexWhere(
      (item) =>
          currentPath == item['route'] ||
          (item['route'] != '/' && currentPath.startsWith(item['route'])),
    );
    if (currentIndex == -1) currentIndex = 0;

    final navItems = items.map((item) {
      return BottomNavigationBarItem(
        icon: Icon(item['icon']),
        label: item['label'],
      );
    }).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      // 🚀 SEKARANG APPA BAR GLOBAL KITA HAPUS TOTAL AGAR TIAP SCREEN BEBAS MENGATUR DIRINYA SENDIRI
      body: widget.child,
      bottomNavigationBar: AppBottomNav(
        currentIndex: currentIndex,
        onTap: (index) {
          final route = items[index]['route'];
          context.go(route);
        },
        items: navItems,
      ),
    );
  }
}
