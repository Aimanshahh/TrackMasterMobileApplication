import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/providers/commands_provider.dart';
import 'package:track_master/providers/location_provider.dart';
import 'package:track_master/screens/send_command/components/command_history_card.dart';
import 'package:track_master/utils/spacing.dart';

class CommandHistoryList extends StatelessWidget {
  const CommandHistoryList({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer2<CommandsProvider, LocationProvider>(
      builder: (context, provider, locationProvider, child) {
        final vehicle = locationProvider.selectedVehicle;
        final history = provider.historyFor(vehicle?.id);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: Spacing.hv(4.0, 1.5),
              child: Text(
                "send_command.history".tr(),
                style: TextStyle(
                  color: AppColors.kdimblueColor,
                  fontSize: Spacing.font(1.8),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            Spacing.y(0.5),
            if (history.isEmpty)
              Padding(
                padding: Spacing.hv(4.0, 1.5),
                child: Text(
                  'No commands sent yet',
                  style: TextStyle(
                    color: AppColors.kgrey,
                    fontSize: Spacing.font(1.4),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              )
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: history.length,
                itemBuilder: (context, index) {
                  return CommandHistoryCard(item: history[index]);
                },
              ),
          ],
        );
      },
    );
  }
}