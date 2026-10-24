import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/providers/fuel_summary_provider.dart';
import 'package:track_master/providers/vehicles_provider.dart';
import 'package:track_master/screens/fuel_summary/components/fuel_summary_appbar.dart';
import 'package:track_master/screens/fuel_summary/components/fleet_fuel_header_card.dart';
import 'package:track_master/screens/fuel_summary/components/date_range_selector_widget.dart';
import 'package:track_master/screens/fuel_summary/components/fuel_card_list.dart';
import 'package:track_master/utils/size_config.dart';
import 'package:track_master/utils/spacing.dart';

/// Presentation screen layer representing the Fuel Summary dashboard metrics.
class FuelSummaryScreen extends StatefulWidget {
  const FuelSummaryScreen({super.key});

  @override
  State<FuelSummaryScreen> createState() => _FuelSummaryScreenState();
}

class _FuelSummaryScreenState extends State<FuelSummaryScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final vehiclesProvider =
          Provider.of<VehiclesProvider>(context, listen: false);
      if (vehiclesProvider.allDevices.isEmpty) {
        await vehiclesProvider.fetchDevices();
      }
      if (mounted) {
        await Provider.of<FuelSummaryProvider>(context, listen: false)
            .fetchFuelSummary(
          context,
          vehiclesProvider.allDevices,
          hasDeviceError: vehiclesProvider.hasError,
          deviceErrorMessage: vehiclesProvider.errorMessage,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.kAppBackground,
      appBar: FuelSummaryAppbar(
        height: SizeConfig.h(10.0),
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          final vehiclesProvider =
              Provider.of<VehiclesProvider>(context, listen: false);
          await vehiclesProvider.refresh();
          if (mounted) {
            await Provider.of<FuelSummaryProvider>(context, listen: false)
                .fetchFuelSummary(
              context,
              vehiclesProvider.allDevices,
              hasDeviceError: vehiclesProvider.hasError,
              deviceErrorMessage: vehiclesProvider.errorMessage,
            );
          }
        },
        color: AppColors.kPrimary,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(
            parent: BouncingScrollPhysics(),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Spacing.y(1.5),
              const FleetFuelHeaderCard(),
              Spacing.y(0.8),
              const DateRangeSelectorWidget(),
              Spacing.y(0.8),
              const FuelCardList(),
              Spacing.y(3.0),
            ],
          ),
        ),
      ),
    );
  }
}
