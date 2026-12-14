import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_feedback.dart';
import '../../report/presentation/analysis_report_page.dart';
import '../providers/mask_controller.dart';
import '../../profile/presentation/subpages/saved_modes_page.dart';
import 'widgets/circular_mode_dial.dart';
import 'widgets/high_intensity_dialog.dart';
import 'widgets/intensity_slider.dart';
import 'widgets/status_metric_card.dart';

class ControlPage extends StatefulWidget {
  const ControlPage({super.key});

  @override
  State<ControlPage> createState() => _ControlPageState();
}

class _ControlPageState extends State<ControlPage> with WidgetsBindingObserver {
  StreamSubscription? _alertSub;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final controller = context.read<MaskController>();
      _alertSub = controller.globalAlertStream.listen((alertKey) {
        if (!mounted) return;
        if (alertKey.contains('Complete')) {
          AppToast.showSuccess(context, context.tr(alertKey));
        } else {
          AppToast.showWarning(context, context.tr(alertKey));
        }
      });
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      context.read<MaskController>().onAppResumed();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _alertSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final double availableHeight = constraints.maxHeight;
            final double extraSpace = (availableHeight - 676.0).clamp(0.0, 140.0);
            final double t = (extraSpace / 140.0).clamp(0.0, 1.0);

            // Compact downward scaling for shorter screens (e.g. iPhone Duo outer display)
            final double compactSpace = (676.0 - availableHeight).clamp(0.0, 90.0);
            final double compactT = (compactSpace / 90.0).clamp(0.0, 1.0);

            // Capped gaps so cards stay cohesive even on ultra-tall viewports
            final double topGap = 6.0 - 4.0 * compactT;
            final double topToCardGap = (4.0 + 4.0 * t - 3.0 * compactT).clamp(1.0, 8.0);
            final double cardGap = (2.0 + 8.0 * t - 2.0 * compactT).clamp(0.0, 10.0);
            final double bottomGap = 12.0 - 6.0 * compactT;
            final double cardVerticalMargin = 4.0 - 1.5 * compactT;

            return CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: topGap),

                      // Top Bar: App Title & Analysis Report Navigation Link (Figma 0:810)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 2.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            // App Title
                            Flexible(
                              child: Text(
                                context.tr('appTitle'),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 19,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textPrimary,
                                  letterSpacing: -0.5,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),

                            // Analysis Report Navigation Button
                            InkWell(
                              onTap: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => const AnalysisReportPage(),
                                  ),
                                );
                              },
                              borderRadius: BorderRadius.circular(16),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      context.tr('analysisReport'),
                                      style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w500,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                    const SizedBox(width: 3),
                                    const Icon(
                                      Icons.arrow_forward_ios_rounded,
                                      size: 11,
                                      color: AppColors.textSecondary,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      SizedBox(height: topToCardGap),

                      // Card 1: Combined Top Status & 4-Metric Bar Card (Figma 0:810 / 18:591)
                      StatusMetricCard(
                        waterBarHeight: 68.0 + 24.0 * t - 20.0 * compactT,
                        verticalPadding: 10.0 + 6.0 * t - 4.0 * compactT,
                        topToBarsGap: 12.0 + 6.0 * t - 6.0 * compactT,
                        verticalMargin: cardVerticalMargin,
                      ),

                      SizedBox(height: cardGap),

                      // Card 2: Center Circular Mode Dial (Beauty Hub) (Figma 0:810 / 18:591)
                      CircularModeDial(
                        verticalPaddingExtra: 10.0 * t - 3.0 * compactT,
                        dialVerticalGapExtra: 26.0 * t - 8.0 * compactT,
                        dialScale: 1.0 - 0.16 * compactT,
                        verticalMargin: cardVerticalMargin,
                        onSaveTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => const SavedModesPage()),
                          );
                        },
                        onCombinationTap: () {
                          final controller = context.read<MaskController>();
                          if (!controller.isConnected) {
                            AppToast.showGoldenToast(
                              context,
                              context.tr('deviceNotConnected'),
                            );
                            return;
                          }
                          controller.switchToCombinationMode();
                        },
                      ),

                      SizedBox(height: cardGap),

                      // Card 3: Intensity Level Slider Card (Figma 0:811)
                      IntensitySlider(
                        verticalPadding: 12.0 + 6.0 * t - 4.0 * compactT,
                        titleToSliderGap: 10.0 + 6.0 * t - 4.0 * compactT,
                        verticalMargin: cardVerticalMargin,
                        onNotConnectedTap: () {
                          AppToast.showGoldenToast(
                            context,
                            context.tr('deviceNotConnected'),
                          );
                        },
                        onBlockedTap: () {
                          AppToast.showGoldenToast(
                            context,
                            context.tr('mustStartBeforeAdjust'),
                          );
                        },
                        onHighIntensityRequested: (targetGear) async {
                          final confirmed = await HighIntensityDialog.show(context);
                          if (confirmed == true && context.mounted) {
                            context.read<MaskController>().setGear(targetGear);
                          }
                        },
                      ),

                      // Fixed comfortable clearance between bottom card and bottom nav bar (12 + 4 card margin = 16pt on standard+)
                      SizedBox(height: bottomGap),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
