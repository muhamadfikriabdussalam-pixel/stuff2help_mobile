import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stuff2help_mobile/core/utils/error_helper.dart';
import 'package:stuff2help_mobile/core/widgets/user_avatar.dart';
import 'package:stuff2help_mobile/features/notification/models/notification_model.dart';
import 'package:stuff2help_mobile/models/user_model.dart';

void main() {
  test('UserModel.fromJson handles int/bool/string types safely', () {
    final user = UserModel.fromJson({
      'id': 7,
      'nama': 'Dewi Lestari',
      'username': 'dewi_l',
      'email': 'dewi@example.com',
      'role': 'Donatur',
      'is_verified': 1,
      'poin': 120,
      'rating': '4.75',
      'foto_profil': 'NULL',
    });

    expect(user.id, 7);
    expect(user.isVerified, isTrue);
    expect(user.poin, 120);
    expect(user.rating, 4.75);
    expect(user.fotoProfil, isNull);
  });

  test('NotificationModel.fromJson handles integer dibaca values', () {
    final notif = NotificationModel.fromJson({
      'id': 1,
      'user_id': 2,
      'judul': 'Reward Poin',
      'pesan': 'Anda mendapat poin',
      'dibaca': 1,
      'created_at': '2026-12-10T07:00:00Z',
      'updated_at': '2026-12-10T07:00:00Z',
    });

    expect(notif.dibaca, isTrue);
    expect(notif.judul, 'Reward Poin');
  });

  test('ErrorHelper.parse extracts Laravel validation messages cleanly', () {
    final dioErr = DioException(
      requestOptions: RequestOptions(path: '/register'),
      response: Response(
        requestOptions: RequestOptions(path: '/register'),
        statusCode: 422,
        data: {
          'message': 'Validation failed',
          'errors': {
            'password': ['The password field confirmation does not match.'],
          },
        },
      ),
    );

    expect(
      ErrorHelper.parse(dioErr),
      'The password field confirmation does not match.',
    );
  });

  testWidgets('UserAvatar renders fallback initial when fotoUrl is null', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: UserAvatar(name: 'Budi', fotoUrl: null),
        ),
      ),
    );

    expect(find.text('B'), findsOneWidget);
  });
}
