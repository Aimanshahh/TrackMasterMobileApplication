import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:track_master/screens/home/screen.dart';
import 'package:track_master/widgets/bottom_navigation_bar/custom_nav_bar.dart';
import 'package:track_master/providers/nav_bar_provider.dart';
import 'package:track_master/screens/dashboard/components/dashboard_appbar.dart';
import 'package:track_master/screens/dashboard/components/custom_circular_chart.dart';
import 'package:track_master/screens/dashboard/components/custom_line_chart.dart';
import 'package:track_master/screens/vehicles/screen.dart';
import 'package:track_master/screens/notifications/screen.dart';
import 'package:track_master/screens/location/screen.dart';
import 'package:track_master/screens/settings/screen.dart';
import 'package:track_master/widgets/text/custom_text.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/widgets/dialog/battery_optimization_dialog.dart';
import 'package:track_master/utils/spacing.dart';
import 'package:track_master/animations/slide_in_from_left_animation.dart';
import 'package:track_master/animations/slide_in_from_right_animation.dart';
import 'package:track_master/animations/slide_in_from_bottom_animation.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  void initState() {
    super.initState();

    // Ask once the first frame is on screen so the rationale dialog never
    // interrupts navigation. It self-gates on Android, exemption state and a
    // weekly cooldown.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      BatteryOptimizationDialog.maybeShow(context);
    });
  }

  @override
  Widget build(BuildContext context) {
    final navProvider = Provider.of<NavBarProvider>(context);

    final List<Widget> screens = [
      const HomeScreen(),
      // SafeArea(
      //   child: Scaffold(
      //     appBar: const DashboardAppbar(),
      //     body: SingleChildScrollView(
      //       child: Padding(
      //         padding: Spacing.hv(5.0, 0),
      //         child: Column(
      //           crossAxisAlignment: CrossAxisAlignment.start,
      //           children: [
      //             const SlideInLeftWidget(
      //               delay: 100,
      //               child: CustomTextWidget(
      //                 text: "Running KM chart",
      //                 style: TextStyle(
      //                   color: AppColors.kdimblueColor,
      //                   fontSize: 20,
      //                   fontWeight: FontWeight.bold,
      //                 ),
      //               ),
      //             ),
      //             Spacing.y(2.5),
      //             const SlideInRightWidget(
      //               delay: 200,
      //               child: CustomLineChart(),
      //             ),
      //             Spacing.y(6),
      //             const SlideInFromBottomAnimation(
      //               delay: 300,
      //               child: CustomSfCircularChart(),
      //             ),
      //             const Center(
      //               child: SlideInLeftWidget(
      //                 delay: 400,
      //                 child: CustomTextWidget(
      //                   text: "Vehicles",
      //                   style: TextStyle(
      //                     color: AppColors.kdimblueColor,
      //                     fontSize: 20,
      //                     fontWeight: FontWeight.bold,
      //                   ),
      //                 ),
      //               ),
      //             ),
      //           ],
      //         ),
      //       ),
      //     ),
      //   ),
      // ),

      const VehiclesScreen(),
      const LocationScreen(),
      const NotificationsScreen(),
      const SettingsScreen(),
    ];

    return Scaffold(
      body: IndexedStack(
        index: navProvider.isSelected,
        children: screens,
      ),
      bottomNavigationBar: const CustomNavBar(),
    );
  }
}
