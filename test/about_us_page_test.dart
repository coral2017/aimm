import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:aimm/core/l10n/app_localizations.dart';
import 'package:aimm/features/control/providers/mask_controller.dart';
import 'package:aimm/features/profile/presentation/subpages/about_us_page.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Widget createTestWidget() {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => MaskController()),
      ],
      child: const MaterialApp(
        localizationsDelegates: [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        locale: Locale('zh', 'CN'),
        home: AboutUsPage(),
      ),
    );
  }

  group('AboutUsPage UI & Contact Us Tests', () {
    testWidgets('Renders Brand Header, Version, and Contact Us section', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // Brand Info
      expect(find.text('Smart Skin Sensor'), findsOneWidget);
      expect(find.text('v1.0.11'), findsOneWidget);
      expect(find.text('当前已是最新版本'), findsOneWidget);

      // Contact Us Section
      expect(find.text('联系我们'), findsOneWidget);

      // 3 Regional Tabs in strict order: 北美, 大中华区, 港澳
      expect(find.text('北美'), findsOneWidget);
      expect(find.text('大中华区'), findsOneWidget);
      expect(find.text('港澳'), findsOneWidget);

      // Screenshot hint guidance
      expect(find.text('💡 可截屏保存二维码，使用微信扫一扫从相册识别'), findsOneWidget);

      // Email Card
      expect(find.text('info@smartskinsensor.com'), findsOneWidget);
      expect(find.text('官方客服邮箱'), findsOneWidget);
      expect(find.text('复制'), findsOneWidget);

      // Copyright
      expect(find.text('© 2026 Smart Skin Sensor. 保留所有权利'), findsOneWidget);
    });

    testWidgets('Regional tabs default to 北美 and switch QR images in order', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // Default selected is 北美 -> assets/images/usa.png
      final usaImageFinder = find.byWidgetPredicate(
        (widget) => widget is Image && (widget.image as AssetImage).assetName == 'assets/images/usa.png',
      );
      expect(usaImageFinder, findsOneWidget);

      // Tap on 大中华区
      await tester.tap(find.text('大中华区'));
      await tester.pumpAndSettle();

      final mainlandImageFinder = find.byWidgetPredicate(
        (widget) => widget is Image && (widget.image as AssetImage).assetName == 'assets/images/mainland.jpg',
      );
      expect(mainlandImageFinder, findsOneWidget);

      // Tap on 港澳
      await tester.tap(find.text('港澳'));
      await tester.pumpAndSettle();

      final hkImageFinder = find.byWidgetPredicate(
        (widget) => widget is Image && (widget.image as AssetImage).assetName == 'assets/images/hongkong.jpg',
      );
      expect(hkImageFinder, findsOneWidget);
    });

    testWidgets('Tapping copy button copies official email to clipboard', (tester) async {
      final log = <MethodCall>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (MethodCall methodCall) async {
          log.add(methodCall);
          return null;
        },
      );

      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('复制'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('复制'));
      await tester.pump();

      // Verify clipboard call was made
      final clipboardCalls = log.where((call) => call.method == 'Clipboard.setData').toList();
      expect(clipboardCalls, isNotEmpty);
      expect(clipboardCalls.first.arguments['text'], equals('info@smartskinsensor.com'));
    });

    testWidgets('Long pressing QR code opens zoomed dialog with screenshot hint', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      final usaImageFinder = find.byWidgetPredicate(
        (widget) => widget is Image && (widget.image as AssetImage).assetName == 'assets/images/usa.png',
      );
      await tester.longPress(usaImageFinder);
      await tester.pumpAndSettle();

      // Zoomed dialog is opened
      expect(find.byType(Dialog), findsOneWidget);
      expect(find.text('💡 可截屏保存二维码，使用微信扫一扫从相册识别'), findsWidgets);

      // Close dialog
      await tester.tap(find.byIcon(Icons.close_rounded));
      await tester.pumpAndSettle();
      expect(find.byType(Dialog), findsNothing);
    });
  });
}
