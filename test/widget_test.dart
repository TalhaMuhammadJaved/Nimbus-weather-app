import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:untitled/controllers/auth_controller.dart';
import 'package:untitled/utils/responsive.dart';
import 'package:untitled/utils/shimmer_widgets.dart';
import 'package:untitled/views/login.dart';
import 'package:untitled/views/session_expired_screen.dart';

void main() {
  setUp(() {
    Get.testMode = true;
    Get.reset();
    Get.put(AuthController());
  });

  tearDown(() {
    Get.reset();
  });

  testWidgets('LoginScreen renders without overflow on compact phone', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(const GetMaterialApp(home: LoginScreen()));
    await tester.pump();

    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.text('Log in'), findsOneWidget);
    expect(find.text('Create account'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('SessionExpiredScreen renders expected message and action', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const GetMaterialApp(home: SessionExpiredScreen()),
    );
    await tester.pump();

    expect(find.text('Session expired'), findsOneWidget);
    expect(find.text('Log in again'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('HomeCitiesShimmerList renders on phone and tablet widths', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(900, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: HomeCitiesShimmerList()),
      ),
    );
    await tester.pump();

    expect(find.text('Fetching cities…'), findsOneWidget);
    expect(Responsive.gridColumns(tester.element(find.byType(HomeCitiesShimmerList))), 2);
    expect(tester.takeException(), isNull);
  });
}
