import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/dashboard_repository.dart';
import '../data/dashboard_service.dart';

final dashboardRepositoryProvider = Provider(
  (ref) => DashboardRepository(DashboardService()),
);

final adminDashboardProvider = FutureProvider<Map<String, dynamic>>((
  ref,
) async {
  return await ref.read(dashboardRepositoryProvider).admin();
});

final donaturDashboardProvider = FutureProvider<Map<String, dynamic>>((
  ref,
) async {
  return await ref.read(dashboardRepositoryProvider).donatur();
});

final driverDashboardProvider = FutureProvider<Map<String, dynamic>>((
  ref,
) async {
  return await ref.read(dashboardRepositoryProvider).driver();
});

final penerimaDashboardProvider = FutureProvider<Map<String, dynamic>>((
  ref,
) async {
  return await ref.read(dashboardRepositoryProvider).penerima();
});
