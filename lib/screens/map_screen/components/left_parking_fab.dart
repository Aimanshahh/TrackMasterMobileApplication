import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:track_master/animations/zoom_tap_widget.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/providers/location_provider.dart';
import 'package:track_master/providers/parking_guard_provider.dart';
import 'package:track_master/utils/size_config.dart';
import 'package:track_master/utils/spacing.dart';

/// Floating action button that activates / deactivates the Instant Parking Guard.
///
/// Appearance:
///   - Round card with a bold "P" label and a parking icon.
///   - Active state → filled gradient (kPrimary → kDriveEndRed) with white icons.
///   - Inactive state → white card with kPrimary tint.
///   - Processing state → spinner overlay; tap is ignored.
///
/// Data flow:
///   Tap ──> ParkingGuardProvider.toggleParkingGuard(device: selectedVehicle)
///
/// Observes two Selector slices to prevent unnecessary rebuilds:
///   1. [ParkingGuardProvider.isParkingLockActive]
///   2. [ParkingGuardProvider.isProcessingLock]
///
/// Rules:
///   - No setState() — Selector + Provider only.
///   - No business logic — all routing through provider.
///   - No hardcoded sizes — SizeConfig + Spacing only.
///   - No raw colors — AppColors only.
class LeftParkingFab extends StatelessWidget {
  const LeftParkingFab({super.key});

  @override
  Widget build(BuildContext context) {
    return Selector<ParkingGuardProvider, _FabState>(
      selector: (_, p) => _FabState(
        isActive: p.isParkingLockActive,
        isProcessing: p.isProcessingLock,
      ),
      shouldRebuild: (prev, next) =>
          prev.isActive != next.isActive ||
          prev.isProcessing != next.isProcessing,
      builder: (context, state, _) {
        return ZoomTapWidget(
          onTap: state.isProcessing
              ? null
              : () {
                  final device = context
                      .read<LocationProvider>()
                      .selectedVehicle;
                  context.read<ParkingGuardProvider>().toggleParkingGuard(
                        context,
                        device: device,
                      );
                },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 280),
            curve: Curves.easeInOut,
            width: SizeConfig.w(12.0),
            height: SizeConfig.w(12.0),
            decoration: BoxDecoration(
              gradient: state.isActive
                  ? const LinearGradient(
                      colors: [AppColors.kPrimary, AppColors.kDriveEndRed],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    )
                  : null,
              color: state.isActive ? null : AppColors.kWhite,
              borderRadius: BorderRadius.circular(SizeConfig.w(3.5)),
              boxShadow: [
                BoxShadow(
                  color: state.isActive
                      ? AppColors.kPrimary.withValues(alpha: 0.45)
                      : AppColors.kBlack.withValues(alpha: 0.12),
                  blurRadius: 14,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: _FabContent(state: state),
          ),
        );
      },
    );
  }
}

// ─── FAB content ─────────────────────────────────────────────────────────────

class _FabContent extends StatelessWidget {
  final _FabState state;

  const _FabContent({required this.state});

  @override
  Widget build(BuildContext context) {
    final Color iconColor =
        state.isActive ? AppColors.kWhite : AppColors.kPrimary;

    if (state.isProcessing) {
      return Center(
        child: SizedBox(
          width: Spacing.icon(5.0),
          height: Spacing.icon(5.0),
          child: CircularProgressIndicator(
            strokeWidth: 2.0,
            valueColor: AlwaysStoppedAnimation<Color>(iconColor),
          ),
        ),
      );
    }

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          Icons.local_parking_rounded,
          color: iconColor,
          size: Spacing.icon(5.5),
        ),
        Spacing.y(0.4),
        Text(
          'P',
          style: TextStyle(
            color: iconColor,
            fontSize: Spacing.font(1.3),
            fontWeight: FontWeight.w900,
            height: 1.0,
          ),
        ),
      ],
    );
  }
}

// ─── Selector data carrier ────────────────────────────────────────────────────

class _FabState {
  final bool isActive;
  final bool isProcessing;

  const _FabState({required this.isActive, required this.isProcessing});
}
