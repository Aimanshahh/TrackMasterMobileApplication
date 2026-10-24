import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/providers/vehicles_provider.dart';
import 'package:track_master/screens/vehicles/components/vehicles_header.dart';
import 'package:track_master/screens/vehicles/components/horizontal_vehicles_list.dart';
import 'package:track_master/screens/vehicles/components/vehicles_detail_list.dart';
import 'package:track_master/utils/spacing.dart';

/// Redesigned Vehicles list screen matching the design screenshot exactly.
///
/// Follows strict architecture rules:
///   - Isolated lifecycle initialization in stateful widget
///   - UI only calls provider methods / selectors
///   - All components separated into /components directory
class VehiclesScreen extends StatefulWidget {
  const VehiclesScreen({super.key});

  @override
  State<VehiclesScreen> createState() => _VehiclesScreenState();
}

class _VehiclesScreenState extends State<VehiclesScreen>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<VehiclesProvider>().fetchDevices();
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
    super.build(context);
    final VehiclesProvider provider = context.read<VehiclesProvider>();

    return SafeArea(
      child: Scaffold(
        backgroundColor: AppColors.kAppBackground,
        body: RefreshIndicator(
          color: AppColors.kPrimary,
          backgroundColor: AppColors.kWhite,
          onRefresh: () => provider.refresh(),
          child: CustomScrollView(
            controller: provider.scrollController,
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            slivers: [
              SliverList(
                delegate: SliverChildListDelegate([
                  // ── Screen title & action header ─────────────────────────
                  const VehiclesHeader(),

                  // ── Horizontal filter pills row ──────────────────────────
                  const HorizontalVehicleList(),
                  Spacing.y(1.0),

                  // ── Vehicle details list items ───────────────────────────
                  const VehiclesDetailsList(),
                ]),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
