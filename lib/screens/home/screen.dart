import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/providers/vehicles_provider.dart';
import 'package:track_master/providers/fuel_price_provider.dart';
import 'package:track_master/screens/home/components/auto_refresh_badge.dart';
import 'package:track_master/screens/home/components/fleet_stat_cards.dart';
import 'package:track_master/screens/home/components/fleet_status_bar_chart.dart';
import 'package:track_master/screens/home/components/fuel_price_card.dart';
import 'package:track_master/screens/home/components/home_header.dart';
import 'package:track_master/screens/home/components/home_hero_card.dart';
import 'package:track_master/screens/home/components/section_header.dart';
import 'package:track_master/services/renewal_reminder_service.dart';
import 'package:track_master/utils/spacing.dart';
import 'package:track_master/widgets/dialog/expiry_warning_dialog.dart';

/// Home screen — fully redesigned mirror dashboard matching the screenshot exactly.
///
/// Layout (top → bottom):
///   1. HomeHeader (Logo, Title, notifications button)
///   2. HomeHeroCard (Good Afternoon greeting, operational status, date, clock)
///   3. Section Overview + AutoRefreshBadge
///   4. FleetStatCards (Running, Idle, Parked cards with custom wave graphics)
///   5. Section Fleet Status
///   6. FleetStatusBarChart (Fleet breakdown card with animated progress bars & thumbs)
///   7. Section Fuel Prices
///   8. FuelPriceCard (Grid of current fuel rates: Petrol, Diesel, LPG, CNG)
///
/// Architecture rules followed:
///   - All data from VehiclesProvider & FuelPriceProvider via Selector/Consumer
///   - Clean separation of UI layout from business logic
///   - All inline components split into their own files
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final vehiclesProvider = context.read<VehiclesProvider>();
      await vehiclesProvider.fetchDevices();

      if (!mounted) return;
      context.read<FuelPriceProvider>().fetchFuelPrices(showLoader: true);

      if (!mounted) return;
      final expiring = vehiclesProvider.allDevices
          .where((d) => d.remainingDays != null && d.remainingDays! <= 30)
          .toList();
      if (expiring.isNotEmpty && !vehiclesProvider.hasShownExpiryDialog) {
        vehiclesProvider.markExpiryDialogShown();

        // Notification + voice reminder. Not awaited, so the dialog is never
        // delayed. Runs once per app launch (same guard as the dialog).
        RenewalReminderService.instance.announce(
          expiring.map((d) {
            // Drop suffixes like "(REMOVAL REQUIRED)" so the voice and the
            // notification only use the plate/name.
            final shortName = d.name.split('(').first.trim();
            return RenewalItem(
              name: shortName.isEmpty ? d.name : shortName,
              isExpired: d.remainingDays! < 0,
              daysLeft: d.remainingDays,
            );
          }).toList(),
        );

        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => ExpiryWarningDialog(expiringDevices: expiring),
        );
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    context.read<VehiclesProvider>().resumeAutoRefresh();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.kAppBackground,
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.kPrimary,
          backgroundColor: AppColors.kWhite,
          onRefresh: () async {
            await Future.wait([
              context.read<VehiclesProvider>().refresh(),
              context.read<FuelPriceProvider>().fetchFuelPrices(showLoader: false),
            ]);
          },
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            slivers: [
              SliverPadding(
                padding: Spacing.hv(4.0, 2.0).copyWith(top: 0),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    // ── App Header ──────────────────────────────────────────
                    const HomeHeader(),
                    Spacing.y(1.5),

                    // ── Hero Greeting Card ──────────────────────────────────
                    const HomeHeroCard(),
                    Spacing.y(3.5),

                    // ── Section: Overview ─────────────────────────────────
                    HomeSectionHeader(
                      title: 'home.overview'.tr(),
                      animationDelay: 0,
                      trailing: const AutoRefreshBadge(),
                    ),
                    Spacing.y(2.0),

                    // ── Fleet Stat Cards ──────────────────────────────────
                    const FleetStatCards(),
                    Spacing.y(3.5),

                    // ── Section: Fleet Status ─────────────────────────────
                    HomeSectionHeader(
                      title: 'home.fleet_status'.tr(),
                      animationDelay: 80,
                    ),
                    Spacing.y(2.0),

                    // ── Animated Progress Bar Chart ───────────────────────
                    const FleetStatusBarChart(),
                    Spacing.y(3.5),

                    // ── Section: Fuel Prices ─────────────────────────────
                    HomeSectionHeader(
                      title: 'home.fuel_prices'.tr(),
                      animationDelay: 160,
                    ),
                    Spacing.y(2.0),

                    // ── Fuel Price Card ───────────────────────────────────
                    const FuelPriceCard(),
                    Spacing.y(2.0),
                  ]),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}