import 'package:flutter/material.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/screens/chat/components/chat_header.dart';
import 'package:track_master/screens/chat/components/chat_grid.dart';
import 'package:track_master/utils/spacing.dart';

class ChatScreen extends StatelessWidget {
  const ChatScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.kAppBackground,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: Spacing.hv(5.0, 2.5),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const ChatHeader(),
                Spacing.y(4.0),
                const ChatGrid(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
