import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:aimm/app.dart';
import 'package:aimm/features/control/presentation/widgets/intensity_slider.dart';
import 'package:aimm/features/control/presentation/widgets/skin_water_bar.dart';

void main() {
  testWidgets('SmartMaskApp smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const SmartMaskApp());
    await tester.pump(const Duration(milliseconds: 200));

    // Verify Control Tab and Mode Selection are rendered
    expect(find.text('Mode Selection'), findsOneWidget);
  });

  testWidgets('ControlPage adapts layout cleanly on iPhone 13 Pro Max without large bottom gap',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(428, 926);
    tester.view.devicePixelRatio = 1.0;
    tester.view.padding = const FakeViewPadding(top: 47, bottom: 34);
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const SmartMaskApp());
    await tester.pump(const Duration(milliseconds: 200));

    // Water bar should expand above compact 68.0 on tall screen
    final waterBar = tester.widget<SkinWaterBar>(find.byType(SkinWaterBar).first);
    expect(waterBar.height, greaterThan(78.0));

    // IntensitySlider should sit near the bottom nav bar (gap <= 20pt)
    final sliderRect = tester.getRect(find.byType(IntensitySlider));
    final bottomNavTop = tester.getTopLeft(find.text('Control')).dy - 37;
    expect(bottomNavTop - sliderRect.bottom, lessThan(20.0));
  });

  testWidgets('ControlPage stays compact without overflow on Redmi Note 7 Pro size',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(393, 720);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const SmartMaskApp());
    await tester.pump(const Duration(milliseconds: 200));

    final waterBar = tester.widget<SkinWaterBar>(find.byType(SkinWaterBar).first);
    expect(waterBar.height, equals(68.0));
    expect(tester.takeException(), isNull);
  });
}
