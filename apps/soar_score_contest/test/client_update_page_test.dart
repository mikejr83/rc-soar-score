import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soar_score_api/soar_score_api.dart';
import 'package:soar_score_contest/pages/client_update_page.dart';
import 'package:soar_score_contest/services/client_update/store_link.dart';

void main() {
  final store = Uri.parse('ms-windows-store://pdp/?productid=9TEST');
  const appKey = ValueKey('the-app');

  Future<List<Uri>> pump(
    WidgetTester tester,
    ClientUpdateStatus status, {
    bool opens = true,
  }) async {
    final opened = <Uri>[];
    await tester.pumpWidget(
      ClientUpdateGate(
        status: status,
        store: store,
        opener: (uri) async {
          opened.add(uri);
          return opens;
        },
        child: const MaterialApp(home: Text('the app', key: appKey)),
      ),
    );
    return opened;
  }

  testWidgets('a current app opens straight away', (tester) async {
    await pump(tester, ClientUpdateStatus.current);

    expect(find.byKey(appKey), findsOneWidget);
    expect(find.text('Update required'), findsNothing);
  });

  testWidgets(
    'a required update blocks the app until the user goes on offline',
    (tester) async {
      await pump(tester, ClientUpdateStatus.required);

      expect(find.text('Update required'), findsOneWidget);
      expect(find.byKey(appKey), findsNothing);

      await tester.tap(find.byKey(const ValueKey('client-update-continue')));
      await tester.pumpAndSettle();

      expect(find.byKey(appKey), findsOneWidget);
    },
  );

  testWidgets('the Store button opens the Store page', (tester) async {
    final opened = await pump(tester, ClientUpdateStatus.required);

    await tester.tap(find.byKey(const ValueKey('client-update-store')));
    await tester.pump();

    expect(opened, [store]);
  });

  testWidgets('says so when the Store cannot be opened', (tester) async {
    await pump(tester, ClientUpdateStatus.required, opens: false);

    await tester.tap(find.byKey(const ValueKey('client-update-store')));
    await tester.pump();

    expect(
      find.textContaining('Could not open the Microsoft Store'),
      findsOneWidget,
    );
  });

  testWidgets('an available update can be dismissed', (tester) async {
    await pump(tester, ClientUpdateStatus.available);

    expect(find.text('Update available'), findsOneWidget);
    expect(find.text('Not now'), findsOneWidget);

    await tester.tap(find.text('Not now'));
    await tester.pumpAndSettle();

    expect(find.byKey(appKey), findsOneWidget);
  });

  test('the Store link names the product, or opens the Store home', () {
    expect(
      storeUri(productId: '9TEST').toString(),
      'ms-windows-store://pdp/?productid=9TEST',
    );
    expect(storeUri(productId: '').toString(), 'ms-windows-store://home');
  });

  testWidgets('the buttons stay reachable in a short window at a large text '
      'size', (tester) async {
    tester.view.physicalSize = const Size(420, 180);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(textScaler: TextScaler.linear(2)),
        child: ClientUpdateGate(
          status: ClientUpdateStatus.required,
          store: store,
          child: const MaterialApp(home: Text('the app', key: appKey)),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    final continueOffline = find.byKey(
      const ValueKey('client-update-continue'),
    );
    await tester.ensureVisible(continueOffline);
    await tester.pumpAndSettle();
    await tester.tap(continueOffline);
    await tester.pumpAndSettle();

    expect(find.byKey(appKey), findsOneWidget);
  });
}
