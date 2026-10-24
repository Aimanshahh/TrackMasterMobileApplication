import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/models/alerts/alert_model.dart';
import 'package:track_master/providers/alerts_management_provider.dart';
import 'package:track_master/providers/vehicles_provider.dart';
import 'package:track_master/screens/create_edit_alert/components/basic_info_card.dart';
import 'package:track_master/screens/create_edit_alert/components/devices_selector_card.dart';
import 'package:track_master/screens/create_edit_alert/components/geofences_selector_card.dart';
import 'package:track_master/utils/size_config.dart';
import 'package:track_master/animations/zoom_tap_widget.dart';
import 'package:track_master/navigations/nav.dart';

class CreateEditAlertScreen extends StatefulWidget {
  final AlertModel? alert;

  const CreateEditAlertScreen({super.key, this.alert});

  @override
  State<CreateEditAlertScreen> createState() => _CreateEditAlertScreenState();
}

class _CreateEditAlertScreenState extends State<CreateEditAlertScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        final provider = context.read<AlertsManagementProvider>();
        if (widget.alert != null) {
          provider.initEditAlert(widget.alert!);
        } else {
          provider.initCreateAlert();
        }

        // Fetch list data needed for dropdown selectors
        provider.fetchGeofences();
        final vehiclesProvider = context.read<VehiclesProvider>();
        if (vehiclesProvider.allDevices.isEmpty) {
          vehiclesProvider.fetchDevices();
        }
      }
    });
  }

  Future<void> _submit() async {
    // Validation is handled entirely inside the Provider
    final success = await context.read<AlertsManagementProvider>().submitAlertForm(
          context,
          alertId: widget.alert?.id,
          alertCreatedAt: widget.alert?.createdAt,
        );
    if (success && mounted) {
      Nav.back();
    }
  }

  @override
  Widget build(BuildContext context) {
    final alertsProvider = context.watch<AlertsManagementProvider>();
    final vehiclesProvider = context.watch<VehiclesProvider>();

    return SafeArea(
      child: Scaffold(
        backgroundColor: AppColors.kAppBackground,
        body: NestedScrollView(
          headerSliverBuilder: (context, innerBoxIsScrolled) => [
            SliverAppBar(
              backgroundColor: AppColors.kAppBackground,
              surfaceTintColor: AppColors.kTransparent,
              shadowColor: AppColors.kTransparent,
              elevation: 0,
              pinned: true,
              automaticallyImplyLeading: false,
              leading: Center(
                child: ZoomTapWidget(
                  onTap: () => Nav.back(),
                  child: Padding(
                    padding: EdgeInsets.all(SizeConfig.w(2.0)),
                    child: Icon(
                      Icons.close_rounded,
                      color: AppColors.kBlack,
                      size: SizeConfig.s(6.0),
                    ),
                  ),
                ),
              ),
              centerTitle: true,
              toolbarHeight: SizeConfig.h(8.5),
              title: Text(
                widget.alert == null ? 'alerts.create_alert_rule'.tr() : 'alerts.edit_alert_rule'.tr(),
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: AppColors.kBlack,
                  fontFamily: 'Mulish',
                ),
              ),
              actions: [
                Padding(
                  padding: EdgeInsets.only(right: SizeConfig.w(4.0)),
                  child: alertsProvider.isLoading
                      ? const Center(
                          child: SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.kPrimary),
                          ),
                        )
                      : ZoomTapWidget(
                          onTap: _submit,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                            decoration: BoxDecoration(
                              color: AppColors.kPrimary,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              'vehicles.save'.tr(),
                              style: const TextStyle(
                                color: AppColors.kWhite,
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                fontFamily: 'Mulish',
                              ),
                            ),
                          ),
                        ),
                ),
              ],
            ),
          ],
          body: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: EdgeInsets.symmetric(horizontal: SizeConfig.w(5.0), vertical: SizeConfig.h(1.0)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                BasicInfoCard(provider: alertsProvider),
                const SizedBox(height: 16),
                DevicesSelectorCard(
                  provider: alertsProvider,
                  devices: vehiclesProvider.allDevices,
                ),
                // Only show geofence selector if alert type is geofence
                if (alertsProvider.selectedType == 'geofence') ...[
                  const SizedBox(height: 16),
                  GeofencesSelectorCard(
                    provider: alertsProvider,
                    geofences: alertsProvider.geofences,
                  ),
                ],
                const SizedBox(height: 30),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
