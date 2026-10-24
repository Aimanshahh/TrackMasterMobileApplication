import 'dart:async';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/providers/profile_provider.dart';
import 'package:track_master/prefs/shared_preference_service.dart';
import 'package:track_master/utils/spacing.dart';

/// Red dashboard Hero card containing user greetings, live status, date, and clock.
///
/// Follows strict architecture rules:
///   - Isolated clock timer using setState to prevent parent rebuilds
///   - Pulls data from ProfileProvider/SharedPreferenceService
///   - Premium styling matching the screenshot exactly
class HomeHeroCard extends StatefulWidget {
  const HomeHeroCard({super.key});

  @override
  State<HomeHeroCard> createState() => _HomeHeroCardState();
}

class _HomeHeroCardState extends State<HomeHeroCard> {
  late DateTime _now;
  Timer? _clockTimer;

  @override
  void initState() {
    super.initState();
    _now = DateTime.now();
    // Clock updates every second, local to this card only
    _clockTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) {
        setState(() => _now = DateTime.now());
      }
    });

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

  String get _greeting {
    final hour = _now.hour;
    if (hour < 12) return 'home.good_morning'.tr();
    if (hour < 17) return 'home.good_afternoon'.tr();
    return 'home.good_evening'.tr();
  }

  String _getUserName(BuildContext context) {
    final user = context.watch<ProfileProvider>().currentUser;
    if (user != null) {
      final name = user.data.customerName;
      if (name.isNotEmpty) return name.split(' ').first;
    }
    final name = SharedPreferenceService.instance.getUserName();
    if (name == null || name.isEmpty) return 'demo';
    return name.split(' ').first;
  }

  @override
  Widget build(BuildContext context) {
    final String formattedDate = DateFormat('EEE, dd MMM yyyy', context.locale.toString()).format(_now);
    final String formattedTime = DateFormat('HH:mm:ss', context.locale.toString()).format(_now);
    return Container(
      width: double.infinity,
      padding: Spacing.all(4.5),
      decoration: BoxDecoration(
        gradient: AppColors.kHeaderGradient,
        borderRadius: Spacing.radius(5.0),
        boxShadow: [
          BoxShadow(
            color: AppColors.kPrimary.withValues(alpha: 0.25),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Left Column
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _greeting,
                  style: TextStyle(
                    color: AppColors.kWhite.withValues(alpha: 0.8),
                    fontSize: Spacing.font(1.5),
                    fontWeight: FontWeight.w400,
                  ),
                ),
                Spacing.y(0.5),
                Text(
                  _getUserName(context),
                  style: TextStyle(
                    color: AppColors.kWhite,
                    fontSize: Spacing.font(2.8),
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Spacing.y(2.5),
                // Pill status badge
                Container(
                  padding: Spacing.hv(2.5, 0.8),
                  decoration: BoxDecoration(
                    color: AppColors.kWhite.withValues(alpha: 0.15),
                    borderRadius: Spacing.radius(5.0),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: Spacing.icon(2.2),
                        height: Spacing.icon(2.2),
                        decoration: const BoxDecoration(
                          color: AppColors.klightGreenColor,
                          shape: BoxShape.circle,
                        ),
                      ),
                      Spacing.x(1.5),
                      Text(
                        'home.all_systems_operational'.tr(),
                        style: TextStyle(
                          color: AppColors.kWhite,
                          fontSize: Spacing.font(1.3),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Right Column
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Calendar
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.calendar_today_rounded,
                    color: AppColors.kWhite.withValues(alpha: 0.85),
                    size: Spacing.icon(4.0),
                  ),
                  Spacing.x(1.5),
                  Text(
                    formattedDate,
                    style: TextStyle(
                      color: AppColors.kWhite.withValues(alpha: 0.9),
                      fontSize: Spacing.font(1.5),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              Spacing.y(4.0),
              // Clock
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.access_time_rounded,
                    color: AppColors.kWhite.withValues(alpha: 0.85),
                    size: Spacing.icon(4.5),
                  ),
                  Spacing.x(1.5),
                  Text(
                    formattedTime,
                    style: TextStyle(
                      color: AppColors.kWhite,
                      fontSize: Spacing.font(2.4),
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
