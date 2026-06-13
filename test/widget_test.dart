import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:koha_mobile_app/main.dart';

void main() {
  testWidgets('Uygulama splash ekranından demo girişe geçer', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const KohaMobileApp());

    expect(find.text('Koha Mobil Kütüphane'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 950));
    await tester.pumpAndSettle();

    expect(find.text('Demo bilgileri'), findsOneWidget);
    expect(find.text('Demo ile giriş yap'), findsOneWidget);
  });

  testWidgets('Demo giriş ana sayfa seçeneklerini açar', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const KohaMobileApp());
    await tester.pump(const Duration(milliseconds: 950));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Demo ile giriş yap'));
    await tester.pumpAndSettle();

    expect(find.text('Ana Sayfa'), findsOneWidget);
    expect(find.text('Kitap Ara'), findsOneWidget);
    expect(find.text('Ödünçlerim'), findsOneWidget);
    expect(find.text('Bildirimler'), findsOneWidget);
    expect(find.text('Güvenlik'), findsOneWidget);
    expect(find.byIcon(Icons.search), findsOneWidget);
  });
}
