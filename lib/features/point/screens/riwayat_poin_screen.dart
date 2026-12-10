import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/widgets/app_empty.dart';
import '../../../core/widgets/app_error.dart';
import '../../../core/widgets/app_loading.dart';
import '../../../core/widgets/custom_app_bar.dart';
import '../providers/point_provider.dart';

class RiwayatPoinScreen extends ConsumerWidget {
  const RiwayatPoinScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(riwayatPoinProvider);

    return Scaffold(
      appBar: const CustomAppBar(title: 'Riwayat Poin'),
      body: async.when(
        loading: () => const AppLoading(),
        error: (e, st) => AppError(
          message: e.toString(),
          onRetry: () => ref.invalidate(riwayatPoinProvider),
        ),
        data: (items) {
          if (items.isEmpty) {
            return const AppEmpty(message: 'Belum ada riwayat poin');
          }

          return RefreshIndicator(
            onRefresh: () async => ref.invalidate(riwayatPoinProvider),
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: items.length,
              itemBuilder: (_, i) {
                final item = items[i];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Colors.green.shade100,
                      child: Text(
                        '+${item.jumlahPoin}',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.green,
                        ),
                      ),
                    ),
                    title: Text(item.keterangan ?? 'Poin dari distribusi'),
                    subtitle: Text(
                      '${item.distribusiJudul}\n${item.createdAt.day}/${item.createdAt.month}/${item.createdAt.year}',
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
