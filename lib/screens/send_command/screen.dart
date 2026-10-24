import 'package:flutter/material.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/screens/send_command/components/command_header.dart';
import 'package:track_master/screens/send_command/components/engine_control_buttons.dart';
import 'package:track_master/screens/send_command/components/command_disclaimer.dart';
import 'package:track_master/screens/send_command/components/command_history_list.dart';
import 'package:track_master/utils/spacing.dart';

class SendCommandScreen extends StatelessWidget {
  const SendCommandScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.kAppBackground,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Padding(
            padding: Spacing.hv(5.0, 2.5),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const CommandHeader(),
                Spacing.y(4.5),
                const EngineControlButtons(),
                Spacing.y(3.5),
                const CommandDisclaimer(),
                Spacing.y(3.5),
                const CommandHistoryList(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
