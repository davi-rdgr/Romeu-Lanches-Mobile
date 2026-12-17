import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:romeu_lanches_mobile/features/notifications/components/push_banner.dart';
import 'package:romeu_lanches_mobile/features/notifications/data/push_messaging.dart';

/// Aviso no topo para notificação recebida com o app aberto.
void main() {
  testWidgets('aparece no topo, toque leva ao destino e some sozinho', (
    tester,
  ) async {
    var tocou = 0;
    await tester.pumpWidget(
      MaterialApp(navigatorKey: appNavigatorKey, home: const Scaffold()),
    );

    showPushBanner(
      appNavigatorKey.currentState!.overlay,
      const ForegroundMessage(
        title: 'Pedido #12 saiu para entrega',
        body: 'Já está a caminho',
        type: 'PEDIDO',
      ),
      onTap: () => tocou++,
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Pedido #12 saiu para entrega'), findsOneWidget);
    expect(
      tester.getTopLeft(find.byKey(const Key('push-banner'))).dy,
      inInclusiveRange(0, 100),
    );

    // Um aviso novo substitui o anterior.
    showPushBanner(
      appNavigatorKey.currentState!.overlay,
      const ForegroundMessage(title: 'Pedido #12 entregue', type: 'PEDIDO'),
      onTap: () => tocou++,
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byKey(const Key('push-banner')), findsOneWidget);

    await tester.tap(find.text('Pedido #12 entregue'));
    await tester.pumpAndSettle();
    expect(tocou, 1);
    expect(find.byKey(const Key('push-banner')), findsNothing);

    // Sozinho, depois de alguns segundos.
    showPushBanner(
      appNavigatorKey.currentState!.overlay,
      const ForegroundMessage(title: 'Promo', type: 'PROMOCAO'),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('push-banner')), findsNothing);
  });
}
