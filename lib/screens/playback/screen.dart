import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:track_master/animations/zoom_tap_widget.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/providers/playback_provider.dart';
import 'package:track_master/screens/location/components/custom_map.dart';
import 'package:track_master/screens/playback/components/playback_appbar.dart';
import 'package:track_master/screens/playback/components/playback_date_row.dart';
import 'package:track_master/utils/size_config.dart';
import 'package:track_master/utils/spacing.dart';

/// Entry screen for the Playback feature.
///
/// Architecture rules:
///  - Pure UI — no business logic, no controllers, no setState().
///  - All interaction is delegated through components which call the provider.
///  - No Provider.of calls here — provider access is encapsulated in components.
class PlaybackScreen extends StatelessWidget {
  const PlaybackScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final double statusBarHeight = MediaQuery.of(context).padding.top;

    return Scaffold(
      body: Stack(
        children: [
          // 1. Background Map
          const Positioned.fill(
            child: CustomMap(),
          ),

          // 2. Floating Top AppBar (calendar tap logic lives in PlaybackAppBar)
          Positioned(
            top: statusBarHeight + SizeConfig.h(1.2),
            left: SizeConfig.w(5.0),
            right: SizeConfig.w(5.0),
            child: const PlaybackAppBar(),
          ),

          // 3. Floating Zoom Controls (right side, above date row)
          Positioned(
            right: SizeConfig.w(5.0),
            bottom: SizeConfig.h(14.0),
            child: Consumer<PlaybackProvider>(
              builder: (context, playback, _) => Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildZoomButton(
                    icon: Icons.add,
                    onTap: () => playback.zoomIn(),
                  ),
                  Spacing.y(0.8),
                  _buildZoomButton(
                    icon: Icons.remove,
                    onTap: () => playback.zoomOut(),
                  ),
                ],
              ),
            ),
          ),

          // 4. Floating Bottom Date Row Selector
          const Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: PlaybackDateRow(),
          ),
        ],
      ),
    );
  }

  Widget _buildZoomButton({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return ZoomTapWidget(
      onTap: onTap,
      child: Container(
        height: SizeConfig.s(9.5),
        width: SizeConfig.s(9.5),
        decoration: BoxDecoration(
          color: AppColors.kWhite,
          borderRadius: BorderRadius.circular(10),
          boxShadow: [
            BoxShadow(
              color: AppColors.kBlack.withValues(alpha: 0.12),
              blurRadius: 6,
              spreadRadius: 1,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Center(
          child: Icon(
            icon,
            color: AppColors.kPrimary,
            size: Spacing.font(2.2),
          ),
        ),
      ),
    );
  }
}

