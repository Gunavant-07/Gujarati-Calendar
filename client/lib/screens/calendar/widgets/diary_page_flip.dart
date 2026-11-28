import 'package:flutter/material.dart';
import '../../../design/app_colors.dart';

/// Animated transition widget simulating turning a diary/calendar page.
/// Complies with docs/design-spec.md Section 3:
/// - Duration ~300ms, Curves.easeInOut
/// - Upward slide on forward / next, downward slide on backward / prev
/// - Thin gold page-edge line (Antique Gold) at top and bottom during transition
/// - Fallback to 150ms cross-fade when reduced-motion is requested
class DiaryPageFlip extends StatelessWidget {
  final Widget child;
  final ValueKey<String> pageKey;
  final bool isForward;
  final VoidCallback? onAnimationComplete;

  const DiaryPageFlip({
    super.key,
    required this.child,
    required this.pageKey,
    this.isForward = true,
    this.onAnimationComplete,
  });

  @override
  Widget build(BuildContext context) {
    final disableAnimations = MediaQuery.of(context).disableAnimations;

    if (disableAnimations) {
      // Accessibility: 150ms simple cross-fade
      return AnimatedSwitcher(
        duration: const Duration(milliseconds: 150),
        switchInCurve: Curves.easeIn,
        switchOutCurve: Curves.easeOut,
        transitionBuilder: (child, animation) {
          return FadeTransition(opacity: animation, child: child);
        },
        child: KeyedSubtree(
          key: pageKey,
          child: child,
        ),
      );
    }

    // Physical diary page-flip transition (~300ms, vertical slide + slight scale + shadow + gold edges)
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      switchInCurve: Curves.easeInOut,
      switchOutCurve: Curves.easeInOut,
      layoutBuilder: (currentChild, previousChildren) {
        return Stack(
          alignment: Alignment.topCenter,
          children: <Widget>[
            ...previousChildren,
            if (currentChild != null) currentChild,
          ],
        );
      },
      transitionBuilder: (Widget child, Animation<double> animation) {
        final isIncoming = child.key == pageKey;

        // Slide offset: forward moves up (-1.0), backward moves down (+1.0)
        final slideOffset = isForward ? -0.15 : 0.15;
        
        final inOffsetAnimation = Tween<Offset>(
          begin: Offset(0.0, -slideOffset),
          end: Offset.zero,
        ).animate(animation);

        final outOffsetAnimation = Tween<Offset>(
          begin: Offset(0.0, slideOffset),
          end: Offset.zero,
        ).animate(animation);

        final scaleAnimation = Tween<double>(
          begin: 0.98,
          end: 1.0,
        ).animate(animation);

        final isDark = Theme.of(context).brightness == Brightness.dark;

        return SlideTransition(
          position: isIncoming ? inOffsetAnimation : outOffsetAnimation,
          child: ScaleTransition(
            scale: scaleAnimation,
            child: Stack(
              children: [
                // The calendar page body with shadow
                Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(4),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.charcoalInk.withValues(alpha: isDark ? 0.4 : 0.08),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: child,
                ),
                
                // Stacked diary page gold edge lines (top & bottom)
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: AnimatedBuilder(
                    animation: animation,
                    builder: (context, _) {
                      return Opacity(
                        opacity: (1.0 - animation.value).clamp(0.0, 1.0),
                        child: Container(
                          height: 2,
                          decoration: BoxDecoration(
                            color: AppColors.antiqueGold,
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.antiqueGold.withValues(alpha: 0.4),
                                blurRadius: 3,
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: AnimatedBuilder(
                    animation: animation,
                    builder: (context, _) {
                      return Opacity(
                        opacity: (1.0 - animation.value).clamp(0.0, 1.0),
                        child: Container(
                          height: 2,
                          decoration: BoxDecoration(
                            color: AppColors.antiqueGold,
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.antiqueGold.withValues(alpha: 0.4),
                                blurRadius: 3,
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
      child: KeyedSubtree(
        key: pageKey,
        child: child,
      ),
    );
  }
}
