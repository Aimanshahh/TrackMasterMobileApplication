import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:track_master/animations/zoom_tap_widget.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/navigations/nav.dart';
import 'package:track_master/providers/profile_provider.dart';
import 'package:track_master/prefs/shared_preference_service.dart';
import 'package:track_master/screens/notifications/screen.dart';
import 'package:track_master/utils/size_config.dart';
import 'package:track_master/utils/spacing.dart';

/// Redesigned Home AppBar.
///
/// - Gradient background (kPrimary → kDriveEndRed)
/// - Shows user greeting from SharedPreferenceService
/// - Live clock updated every second via a display-only Timer
/// - Menu / notification icons use ZoomTapWidget
///
/// Rules followed:
///   - No business logic here — display only
///   - Timer is purely for clock rendering; no state management
///   - setState used only for the live clock (display value) — intentionally
///     isolated inside this PreferredSizeWidget so it never triggers any
///     provider rebuild
class HomeAppBar extends StatefulWidget implements PreferredSizeWidget {
  const HomeAppBar({super.key});

  @override
  State<HomeAppBar> createState() => _HomeAppBarState();

  @override
  Size get preferredSize => Size.fromHeight(SizeConfig.h(20.0));
}

class _HomeAppBarState extends State<HomeAppBar> {
  late DateTime _now;
  Timer? _clockTimer;

  @override
  void initState() {
    super.initState();
    _now = DateTime.now();
    // Tick every second for live clock — display-only, no business logic
    _clockTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) {
        setState(() => _now = DateTime.now());
      }
    });

    // Fetch user profile data on dashboard load
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<ProfileProvider>().fetchProfileData();
      }
    });
  }

  @override
  void dispose() {
    _clockTimer?.cancel();
    super.dispose();
  }

  String get _formattedDate => DateFormat('EEE, dd MMM yyyy').format(_now);
  String get _formattedTime => DateFormat('HH:mm:ss').format(_now);
  String get _greeting {
    final hour = _now.hour;
    if (hour < 12) return 'Good Morning';
    if (hour < 17) return 'Good Afternoon';
    return 'Good Evening';
  }

  String _getUserName(BuildContext context) {
    final user = context.watch<ProfileProvider>().currentUser;
    if (user != null) {
      final name = user.data.customerName;
      if (name.isNotEmpty) return name.split(' ').first;
    }
    final name = SharedPreferenceService.instance.getUserName();
    if (name == null || name.isEmpty) return 'Fleet Manager';
    // Show first name only
    return name.split(' ').first;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: AppColors.kHeaderGradient,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(28),
          bottomRight: Radius.circular(28),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: Spacing.hv(4.5, 1.5),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // ── Top row: menu | title | notification ──
              SizedBox(
                height: Spacing.icon(15.0),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Text(
                            'TRACKMASTER',
                            style: TextStyle(
                              color: AppColors.kWhite,
                              fontSize: Spacing.font(2.1),
                              fontWeight: FontWeight.w900,
                              letterSpacing: 2.0,
                            ),
                          ),
                          Text(
                            'Fleet Dashboard',
                            style: TextStyle(
                              color: AppColors.kWhite.withValues(alpha: 0.80),
                              fontSize: Spacing.font(1.6),
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: ZoomTapWidget(
                        onTap: () => Scaffold.of(context).openDrawer(),
                        child: Image.asset(
                          'assets/icons/logos/logo.png',
                          width: Spacing.icon(15.0),
                          height: Spacing.icon(15.0),
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: ZoomTapWidget(
                        onTap: () => Nav.to(const NotificationsScreen()),
                        child: Container(
                          padding: Spacing.all(2.0),
                          decoration: BoxDecoration(
                            color: AppColors.kWhite.withValues(alpha: 0.18),
                            borderRadius: Spacing.radius(2.5),
                          ),
                          child: HugeIcon(
                            icon: HugeIcons.strokeRoundedNotification01,
                            color: AppColors.kWhite,
                            size: Spacing.icon(6.0),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              Spacing.y(1.5),

              // ── Bottom row: greeting | date+time ──
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _greeting,
                        style: TextStyle(
                          color: AppColors.kWhite.withValues(alpha: 0.80),
                          fontSize: Spacing.font(1.6),
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                      Text(
                        _getUserName(context),
                        style: TextStyle(
                          color: AppColors.kWhite,
                          fontSize: Spacing.font(2.2),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        _formattedDate,
                        style: TextStyle(
                          color: AppColors.kWhite.withValues(alpha: 0.80),
                          fontSize: Spacing.font(1.5),
                        ),
                      ),
                      Row(
                        children: [
                          Icon(
                            Icons.access_time_rounded,
                            color: AppColors.kWhite.withValues(alpha: 0.85),
                            size: Spacing.icon(3.5),
                          ),
                          Spacing.x(0.8),
                          Text(
                            _formattedTime,
                            style: TextStyle(
                              color: AppColors.kWhite,
                              fontSize: Spacing.font(1.7),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
