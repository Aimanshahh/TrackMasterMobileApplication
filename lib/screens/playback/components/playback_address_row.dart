import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/providers/playback_provider.dart';
import 'package:track_master/utils/spacing.dart';

/// Shows a location pin icon followed by the current/last known address of
/// the vehicle, matching the address row in the design image.
///
/// Architecture: pure UI — reads Provider, no logic, no setState.
class PlaybackAddressRow extends StatelessWidget {
  const PlaybackAddressRow({super.key});

  @override
  Widget build(BuildContext context) {
    return Selector<PlaybackProvider, String>(
      selector: (_, p) => p.currentAddressLabel,
      builder: (context, address, _) {
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.location_pin,
              color: AppColors.kPrimary,
              size: Spacing.font(1.8),
            ),
            Spacing.x(1.5),
            Expanded(
              child: Text(
                address,
                style: TextStyle(
                  fontSize: Spacing.font(1.25),
                  color: AppColors.kSubtitleColor,
                  fontWeight: FontWeight.w500,
                  height: 1.4,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        );
      },
    );
  }
}
