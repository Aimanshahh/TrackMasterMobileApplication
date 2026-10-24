import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:track_master/animations/zoom_tap_widget.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/models/devices/device_model.dart';
import 'package:track_master/models/devices/vehicle_status.dart';
import 'package:track_master/navigations/nav.dart';
import 'package:track_master/providers/location_provider.dart';
import 'package:track_master/providers/vehicles_provider.dart';
import 'package:track_master/screens/location/screen.dart';
import 'package:track_master/screens/vehicle_summary/screen.dart';
import 'package:track_master/utils/size_config.dart';
import 'package:track_master/prefs/shared_preference_service.dart';
import 'package:track_master/providers/fuel_price_provider.dart';
import 'package:track_master/utils/spacing.dart';

/// Pure display widget — contains ZERO logic, ZERO async.
///
/// All actions delegate to [VehiclesProvider] or [LocationProvider].
/// All display strings come from pre-computed [DeviceModel] properties.
class VehicleCard extends StatelessWidget {
  final DeviceModel device;

  const VehicleCard({super.key, required this.device});

  String _getVehicleIconAsset() {
    return device.vehicleIconAsset;
  }

  @override
  Widget build(BuildContext context) {
    final LocationProvider locationProvider = context.read<LocationProvider>();

    return ZoomTapWidget(
      // Whole card tap -> select vehicle and navigate to Live Map
      onTap: () {
        locationProvider.selectVehicle(device);
        Nav.to(const LocationScreen());
      },
      child: Container(
        margin: EdgeInsets.symmetric(
          horizontal: SizeConfig.w(3.5),
          vertical: SizeConfig.h(0.6),
        ),
        decoration: BoxDecoration(
          color: AppColors.kWhite,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
              color: AppColors.kLighterGreyBorderColor.withValues(alpha: .4)),
          boxShadow: [
            BoxShadow(
              color: AppColors.kBlack.withValues(alpha: 0.03),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: SizeConfig.w(3.0),
            vertical: SizeConfig.h(1.5),
          ),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Left: Vehicle image ─────────────────────────────────────────────
                Align(
                  alignment: Alignment.center,
                  child: SizedBox(
                    width: SizeConfig.w(22.0),
                    height: SizeConfig.h(8.0),
                    child: Image.asset(
                      _getVehicleIconAsset(),
                      fit: BoxFit.contain,
                      errorBuilder: (_, __, ___) => Icon(
                        Icons.directions_car_rounded,
                        size: SizeConfig.s(10),
                        color: AppColors.kGrey50,
                      ),
                    ),
                  ),
                ),
                SizedBox(width: SizeConfig.w(2.5)),

              // ── Middle: Details column ────────────────────────────────────────────
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Row 1: Vehicle name + speed
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            device.name,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: Spacing.font(1.7),
                              fontWeight: FontWeight.w900,
                              color: AppColors.kBlack,
                              letterSpacing: 0.2,
                            ),
                          ),
                        ),
                        SizedBox(width: SizeConfig.w(2.0)),
                        Text(
                          device.speedDisplay,
                          style: TextStyle(
                            fontSize: Spacing.font(1.6),
                            fontWeight: FontWeight.w800,
                            color: AppColors.kbluelight,
                          ),
                        ),
                      ],
                    ),
                    Spacing.y(0.8),

                    // Row 2: Formatted timestamp
                    Row(
                      children: [
                        Icon(
                          Icons.access_time_rounded,
                          color: AppColors.kSubtitleColor,
                          size: Spacing.icon(3.5),
                        ),
                        Spacing.x(1.5),
                        Flexible(
                          child: Text(
                            device.formattedTime,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: AppColors.kSubtitleColor,
                              fontSize: Spacing.font(1.4),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                    Spacing.y(0.6),

                    // Row 3: Address
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.location_on_rounded,
                          color: AppColors.kSubtitleColor,
                          size: Spacing.icon(3.5),
                        ),
                        Spacing.x(1.5),
                        Flexible(
                          child: Text(
                            device.displayAddress,
                            style: TextStyle(
                              color: AppColors.kSubtitleColor,
                              fontSize: Spacing.font(1.4),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                    Spacing.y(1.5),
                    Wrap(
                      spacing: SizeConfig.w(2.0),
                      runSpacing: SizeConfig.h(0.8),
                      children: [
                        _StatusChip(
                          icon: Icons.vpn_key_outlined,
                          label: device.isEngineOn
                              ? 'vehicles.ignition_on'.tr()
                              : 'vehicles.ignition_off'.tr(),
                          color: device.isEngineOn
                              ? AppColors.klightGreenColor
                              : AppColors.kborderGrey,
                          bgColor: device.isEngineOn
                              ? AppColors.klightGreenColor
                                  .withValues(alpha: 0.12)
                              : AppColors.kborderGrey.withValues(alpha: 0.12),
                        ),
                        _StatusChip(
                          icon: Icons.alt_route_rounded,
                          label: '${device.todayKm} km',
                          color: AppColors.kbluelight,
                          bgColor: AppColors.kbluelight.withValues(alpha: 0.12),
                        ),
                        _StatusChip(
                          icon: device.isCharging
                              ? Icons.battery_charging_full_rounded
                              : Icons.battery_alert_rounded,
                          label: device.isCharging
                              ? 'vehicles.battery_connected'.tr()
                              : 'vehicles.battery_disconnected'.tr(),
                          color: device.isCharging
                              ? AppColors.klightGreenColor
                              : AppColors.kRed,
                          bgColor: (device.isCharging
                                  ? AppColors.klightGreenColor
                                  : AppColors.kRed)
                              .withValues(alpha: 0.12),
                        ),
                        if (device.deviceData?.batteryPercentage != null)
                          _StatusChip(
                            icon: Icons.battery_3_bar_rounded,
                            label: 'vehicles.battery_level'.tr(args: [
                              device.deviceData!.batteryPercentage!.round().toString()
                            ]),
                            color: AppColors.korangelight,
                            bgColor:
                                AppColors.korangelight.withValues(alpha: 0.12),
                          ),
                        _StatusChip(
                          icon: Icons.calendar_month_rounded,
                          label: 'vehicles.expiry_date'.tr(args: [
                            device.formattedExpirationDate
                          ]),
                          color: (device.remainingDays != null &&
                                  device.remainingDays! <= 10)
                              ? AppColors.kRed
                              : (device.remainingDays != null &&
                                      device.remainingDays! <= 30)
                                  ? AppColors.korangelight
                                  : AppColors.klightGreenColor,
                          bgColor: ((device.remainingDays != null &&
                                      device.remainingDays! <= 10)
                                  ? AppColors.kRed
                                  : (device.remainingDays != null &&
                                          device.remainingDays! <= 30)
                                      ? AppColors.korangelight
                                      : AppColors.klightGreenColor)
                              .withValues(alpha: 0.12),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              SizedBox(width: SizeConfig.w(2.5)),

              // ── Right Column: Status pill + vertical action buttons ────────────────
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  // Status Pill (Online / Offline)
                  Container(
                    padding: Spacing.hv(2.5, 0.5),
                    decoration: BoxDecoration(
                      color: (device.isOnline
                              ? AppColors.klightGreenColor
                              : AppColors.kRed)
                          .withValues(alpha: 0.12),
                      borderRadius: Spacing.radius(5.0),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: Spacing.icon(1.6),
                          height: Spacing.icon(1.6),
                          decoration: BoxDecoration(
                            color: device.isOnline
                                ? AppColors.klightGreenColor
                                : AppColors.kRed,
                            shape: BoxShape.circle,
                          ),
                        ),
                        Spacing.x(1.2),
                        Text(
                          device.isOnline
                              ? 'vehicles.online'.tr()
                              : 'vehicles.offline'.tr(),
                          style: TextStyle(
                            color: device.isOnline
                                ? AppColors.klightGreenColor
                                : AppColors.kRed,
                            fontSize: Spacing.font(1.3),
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Spacing.y(2.5),

                  // Actions list vertical
                  Column(
                    children: [
                      // WiFi Button
                      ZoomTapWidget(
                        onTap: null,
                        child: _ActionBtn(
                          icon: Icons.wifi_rounded,
                          bgColor: device.isOnline
                              ? AppColors.klightGreenColor
                              : AppColors.kRed,
                        ),
                      ),
                      Spacing.y(1.2),

                      // Lock/Unlock Button
                      ZoomTapWidget(
                        onTap: () =>
                            _showLockConfirmDialog(context, locationProvider),
                        child: _ActionBtn(
                          icon: device.isLocked
                              ? Icons.lock_rounded
                              : Icons.lock_open_rounded,
                          bgColor: device.isLocked
                              ? AppColors.kRed
                              : AppColors.klightGreenColor,
                        ),
                      ),
                      Spacing.y(1.2),

                      // Play/Playback Button
                      ZoomTapWidget(
                        onTap: () {
                          locationProvider.selectVehicle(device);
                          Nav.to(const LocationScreen());
                        },
                        child: const _ActionBtn(
                          icon: Icons.play_arrow_rounded,
                          bgColor: AppColors.kBlack,
                        ),
                      ),
                      Spacing.y(1.2),

                      // Reports/Summary Button
                      ZoomTapWidget(
                        onTap: () =>
                            Nav.to(VehicleSummaryScreen(device: device)),
                        child: const _ActionBtn(
                          icon: Icons.bar_chart_rounded,
                          bgColor: AppColors.korangelight,
                        ),
                      ),
                      Spacing.y(1.2),

                      // Info/Details Button
                      ZoomTapWidget(
                        onTap: () => _showDetailsDialog(context, device),
                        child: const _ActionBtn(
                          icon: Icons.info_outline_rounded,
                          bgColor: AppColors.kbluelight,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
        ),
      ),
    );
  }

  /// Shows a confirmation dialog before sending a real engine lock/unlock command.
  void _showLockConfirmDialog(
      BuildContext context, LocationProvider locationProvider) {
    final bool currentlyLocked = device.isLocked;
    final String actionTitle = currentlyLocked
        ? 'vehicles.unlock_engine'.tr()
        : 'vehicles.lock_engine'.tr();
    final String actionLabel = currentlyLocked
        ? 'vehicles.resume_engine'.tr()
        : 'vehicles.stop_engine'.tr();
    final Color actionColor =
        currentlyLocked ? AppColors.klightGreenColor : AppColors.kRed;

    showDialog(
      context: context,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: AppColors.kWhite,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: SizeConfig.w(6.0),
              vertical: SizeConfig.h(2.5),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Container(
                      height: SizeConfig.s(8.0),
                      width: SizeConfig.s(8.0),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: actionColor.withValues(alpha: 0.1),
                      ),
                      child: Center(
                        child: Icon(
                          currentlyLocked
                              ? Icons.lock_open_rounded
                              : Icons.lock_rounded,
                          color: actionColor,
                          size: SizeConfig.s(4.5),
                        ),
                      ),
                    ),
                    SizedBox(width: SizeConfig.w(3.0)),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            actionTitle,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: SizeConfig.textMultiplier * 1.7,
                              color: AppColors.kBlack,
                            ),
                          ),
                          Text(
                            device.name,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: SizeConfig.textMultiplier * 1.3,
                              color: AppColors.kborderGrey,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: SizeConfig.h(1.5)),
                const Divider(color: AppColors.kLightGreyBorder, height: 1),
                SizedBox(height: SizeConfig.h(1.5)),
                Text(
                  currentlyLocked
                      ? 'vehicles.unlock_confirm'.tr()
                      : 'vehicles.lock_confirm'.tr(),
                  style: TextStyle(
                    fontSize: SizeConfig.textMultiplier * 1.35,
                    color: AppColors.kSubtitleColor,
                    height: 1.5,
                  ),
                ),
                SizedBox(height: SizeConfig.h(2.0)),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Nav.back(),
                        style: OutlinedButton.styleFrom(
                          padding:
                              EdgeInsets.symmetric(vertical: SizeConfig.h(1.2)),
                          side: const BorderSide(
                              color: AppColors.kLighterGreyBorderColor),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10)),
                        ),
                        child: Text(
                          'vehicles.cancel'.tr(),
                          style: TextStyle(
                            color: AppColors.kborderGrey,
                            fontWeight: FontWeight.w600,
                            fontSize: SizeConfig.textMultiplier * 1.4,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: SizeConfig.w(3.0)),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          Nav.back();
                          locationProvider.toggleDeviceLockState(
                              context, device);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: actionColor,
                          padding:
                              EdgeInsets.symmetric(vertical: SizeConfig.h(1.2)),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10)),
                          elevation: 0,
                        ),
                        child: Text(
                          actionLabel,
                          style: TextStyle(
                            color: AppColors.kWhite,
                            fontWeight: FontWeight.bold,
                            fontSize: SizeConfig.textMultiplier * 1.4,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showDetailsDialog(BuildContext context, DeviceModel device) {
    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          backgroundColor: AppColors.kWhite,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: SizeConfig.w(6.0),
              vertical: SizeConfig.h(2.5),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Container(
                      height: SizeConfig.s(8.0),
                      width: SizeConfig.s(8.0),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.kPrimary.withValues(alpha: 0.08),
                      ),
                      child: const Center(
                        child: Icon(
                          Icons.info_outline_rounded,
                          color: AppColors.kPrimary,
                          size: 20,
                        ),
                      ),
                    ),
                    SizedBox(width: SizeConfig.w(3.0)),
                    Text(
                      'vehicles.vehicle_details'.tr(),
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: SizeConfig.textMultiplier * 1.6,
                        color: AppColors.kBlack,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: SizeConfig.h(1.5)),
                const Divider(color: AppColors.kLightGreyBorder, height: 1),
                SizedBox(height: SizeConfig.h(1.5)),
                _buildInfoRow('vehicles.name'.tr(), device.name),
                _buildInfoRow('vehicles.plate_number'.tr(), device.plateNumber ?? "-"),
                _buildInfoRow('vehicles.sim_number'.tr(), device.simNumber ?? "-"),
                _buildInfoRow('vehicles.imei'.tr(), device.imei ?? "-"),
                _buildInfoRow('vehicles.protocol'.tr(), device.protocol ?? "-"),
                _buildInfoRow('vehicles.owner'.tr(), device.objectOwner ?? "-"),
                _buildInfoRow('vehicles.notes'.tr(), device.additionalNotes ?? "-"),
                _buildInfoRow(
                  'vehicles.fuel_average'.tr(),
                  "${SharedPreferenceService.instance.getFuelAverage(device.id ?? 0).toStringAsFixed(1)} km/l",
                ),
                _buildInfoRow(
                  'vehicles.fuel_type'.tr(),
                  SharedPreferenceService.instance.getFuelType(device.id ?? 0),
                ),
                SizedBox(height: SizeConfig.h(2.0)),
                ElevatedButton(
                  onPressed: () {
                    Nav.back();
                    _showFuelSettingsDialog(context, device);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.kbluelight,
                    foregroundColor: AppColors.kBlack,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    padding: EdgeInsets.symmetric(vertical: SizeConfig.h(1.2)),
                  ),
                  child: Text(
                    'vehicles.configure_fuel'.tr(),
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: SizeConfig.textMultiplier * 1.4,
                    ),
                  ),
                ),
                SizedBox(height: SizeConfig.h(1.0)),
                TextButton(
                  onPressed: () => Nav.back(),
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.symmetric(vertical: SizeConfig.h(1.2)),
                    backgroundColor: AppColors.kPrimary.withValues(alpha: 0.08),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: Text(
                    'vehicles.close'.tr(),
                    style: TextStyle(
                      color: AppColors.kPrimary,
                      fontWeight: FontWeight.bold,
                      fontSize: SizeConfig.textMultiplier * 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildInfoRow(String label, String value) {
    final displayValue = (value.isEmpty || value == "null") ? "-" : value;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: SizeConfig.h(0.5)),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.w400,
              color: AppColors.kborderGrey,
              fontSize: SizeConfig.textMultiplier * 1.3,
            ),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              displayValue,
              textAlign: TextAlign.end,
              style: TextStyle(
                fontWeight: FontWeight.w500,
                color: AppColors.kBlack,
                fontSize: SizeConfig.textMultiplier * 1.3,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Small reusable action button ─────────────────────────────────────────────

class _ActionBtn extends StatelessWidget {
  final IconData icon;
  final Color bgColor;
  final bool isDisabled;

  const _ActionBtn({
    required this.icon,
    required this.bgColor,
    this.isDisabled = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: SizeConfig.s(6.5),
      width: SizeConfig.s(6.5),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color:
            isDisabled ? AppColors.kborderGrey.withValues(alpha: 0.3) : bgColor,
      ),
      child: Icon(
        icon,
        color: isDisabled ? AppColors.kborderGrey : AppColors.kWhite,
        size: SizeConfig.s(3.75),
      ),
    );
  }
}

// ─── Small reusable status chip ──────────────────────────────────────────────

class _StatusChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final Color bgColor;

  const _StatusChip({
    required this.icon,
    required this.label,
    required this.color,
    required this.bgColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: SizeConfig.w(1.8),
        vertical: SizeConfig.h(0.4),
      ),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: SizeConfig.s(3.2),
            color: color,
          ),
          SizedBox(width: SizeConfig.w(1.0)),
          Text(
            label,
            style: TextStyle(
              fontSize: SizeConfig.textMultiplier * 1.15,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

void _showFuelSettingsDialog(BuildContext context, DeviceModel device) {
  final provider = Provider.of<VehiclesProvider>(context, listen: false);
  provider.initFuelSettings(device.id ?? 0);

  showDialog(
    context: context,
    builder: (dialogContext) {
      return Consumer<VehiclesProvider>(
        builder: (context, provider, _) {
          final double currentAvg =
              SharedPreferenceService.instance.getFuelAverage(device.id ?? 0);
          final double parsedAvg =
              double.tryParse(provider.fuelAvgController.text) ?? currentAvg;
          final String selectedFuelType = provider.selectedFuelType;

          final fuelPriceModel =
              Provider.of<FuelPriceProvider>(context, listen: false).fuelPrice;
          double activePrice = 270.0;
          if (fuelPriceModel != null) {
            switch (selectedFuelType.toLowerCase()) {
              case 'diesel':
                activePrice = fuelPriceModel.diesel;
                break;
              case 'lpg':
                activePrice = fuelPriceModel.lpg;
                break;
              case 'cng':
                activePrice = fuelPriceModel.cng;
                break;
              case 'petrol':
              default:
                activePrice = fuelPriceModel.petrol;
                break;
            }
          } else {
            switch (selectedFuelType.toLowerCase()) {
              case 'diesel':
                activePrice =
                    SharedPreferenceService.instance.getCachedDieselPrice();
                break;
              case 'lpg':
                activePrice =
                    SharedPreferenceService.instance.getCachedLpgPrice();
                break;
              case 'cng':
                activePrice =
                    SharedPreferenceService.instance.getCachedCngPrice();
                break;
              case 'petrol':
              default:
                activePrice =
                    SharedPreferenceService.instance.getCachedPetrolPrice();
                break;
            }
          }

          final double costPerKm =
              parsedAvg > 0 ? (activePrice / parsedAvg) : 0.0;

          return Dialog(
            backgroundColor: AppColors.kWhite,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8.0),
                          decoration: BoxDecoration(
                            color: AppColors.kbluelight.withValues(alpha: 0.12),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.propane_tank_outlined,
                            color: AppColors.kbluelight,
                            size: 24,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'vehicles.configure_fuel'.tr(),
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: AppColors.kdimblueColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    const Divider(
                        color: AppColors.kLighterGreyBorderColor, height: 1),
                    const SizedBox(height: 16),
                    Text(
                      'vehicles.fuel_avg_label'.tr(),
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                        color: AppColors.kSubtitleColor,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: provider.fuelAvgController,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      style: const TextStyle(color: Colors.black),
                      decoration: InputDecoration(
                        hintText: 'vehicles.enter_fuel_average'.tr(),
                        filled: true,
                        fillColor: AppColors.kLightGreyBg,
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 12),
                        border: OutlineInputBorder(
                           borderRadius: BorderRadius.circular(10),
                           borderSide: BorderSide.none,
                        ),
                        suffixText: "km/l",
                        suffixStyle: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppColors.kborderGrey),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'vehicles.fuel_type_label'.tr(),
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                        color: AppColors.kSubtitleColor,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: ['Petrol', 'Diesel', 'LPG', 'CNG'].map((type) {
                        final isSelected = selectedFuelType.toLowerCase() ==
                            type.toLowerCase();
                        Color activeChipColor = AppColors.kbluelight;
                        if (type == 'Diesel')
                          activeChipColor = AppColors.korangelight;
                        if (type == 'LPG')
                          activeChipColor = AppColors.klightGreenColor;
                        if (type == 'CNG') activeChipColor = AppColors.kRed;

                        String localizedType = type;
                        if (type == 'Petrol') localizedType = 'vehicles.petrol'.tr();
                        if (type == 'Diesel') localizedType = 'vehicles.diesel'.tr();
                        if (type == 'LPG') localizedType = 'vehicles.lpg'.tr();
                        if (type == 'CNG') localizedType = 'vehicles.cng'.tr();

                        return ChoiceChip(
                          label: Text(
                            localizedType,
                            style: TextStyle(
                              color: isSelected
                                  ? AppColors.kWhite
                                  : AppColors.kBlack,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                          selected: isSelected,
                          selectedColor: activeChipColor,
                          backgroundColor: AppColors.kLightGreyBg,
                          checkmarkColor: AppColors.kWhite,
                          onSelected: (selected) {
                            if (selected) {
                              provider.setSelectedFuelType(type);
                            }
                          },
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 20),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.kPrimary.withValues(alpha: 0.05),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: AppColors.kPrimary.withValues(alpha: 0.12),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'vehicles.current_rate'.tr(args: [
                                  selectedFuelType.toLowerCase() == 'petrol'
                                      ? 'vehicles.petrol'.tr()
                                      : selectedFuelType.toLowerCase() == 'diesel'
                                          ? 'vehicles.diesel'.tr()
                                          : selectedFuelType.toLowerCase() == 'lpg'
                                              ? 'vehicles.lpg'.tr()
                                              : selectedFuelType.toLowerCase() == 'cng'
                                                  ? 'vehicles.cng'.tr()
                                                  : selectedFuelType
                                ]),
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.kSubtitleColor,
                                ),
                              ),
                              Text(
                                "Rs. ${activePrice.toStringAsFixed(2)} / L",
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.kBlack,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'vehicles.estimated_cost'.tr(),
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.kSubtitleColor,
                                ),
                              ),
                              Text(
                                parsedAvg > 0
                                    ? "Rs. ${costPerKm.toStringAsFixed(2)} / km"
                                    : "N/A",
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.kPrimary,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(
                          child: TextButton(
                            onPressed: () => Nav.back(),
                            style: TextButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              backgroundColor: AppColors.kLightGreyBg,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            child: Text(
                              'vehicles.cancel'.tr(),
                              style: const TextStyle(
                                color: AppColors.kBlack,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () {
                              provider.saveFuelSettings(context);
                            },
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              backgroundColor: AppColors.kbluelight,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            child: Text(
                              'vehicles.save'.tr(),
                              style: const TextStyle(
                                color: AppColors.kWhite,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      );
    },
  );
}
