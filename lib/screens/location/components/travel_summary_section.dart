import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/navigations/nav.dart';
import 'package:track_master/providers/location_provider.dart';
import 'package:track_master/screens/location/components/travel_summary_stat_card.dart';
import 'package:track_master/utils/spacing.dart';
import 'package:track_master/models/devices/device_model.dart';
import 'package:track_master/prefs/shared_preference_service.dart';
import 'package:track_master/providers/vehicles_provider.dart';
import 'package:track_master/providers/fuel_price_provider.dart';

/// Displays the Travel Summary block: distance traveled today, max speed,
/// fuel used, fuel cost, running time, and stop time.
///
/// All data is sourced exclusively from [LocationProvider] getters —
/// no business logic is present in this widget.
class TravelSummarySection extends StatelessWidget {
  const TravelSummarySection({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<LocationProvider>(
      builder: (context, provider, _) {
        final colorScheme = Theme.of(context).colorScheme;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Header ───────────────────────────────────────────────────────
            Row(
              children: [
                Container(
                  padding: Spacing.all(2.5),
                  decoration: const BoxDecoration(
                    color: AppColors.kPrimary,
                    shape: BoxShape.circle,
                  ),
                  child: Image.asset(
                    'assets/icons/logos/travel.png',
                    color: AppColors.kWhite,
                    width: Spacing.icon(5.5),
                    height: Spacing.icon(5.5),
                  ),
                ),
                Spacing.x(3.0),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'location.travel_summary'.tr(),
                      style: TextStyle(
                        fontSize: Spacing.font(1.9),
                        fontWeight: FontWeight.bold,
                        color: AppColors.kdimblueColor,
                      ),
                    ),
                    Spacing.y(0.2),
                    Text(
                      'location.todays_overview'.tr(),
                      style: TextStyle(
                        fontSize: Spacing.font(1.3),
                        color: AppColors.kgrey,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            Spacing.y(1.5),

            // ── Distance + Max Speed card ─────────────────────────────────────
            Container(
              width: double.infinity,
              padding: Spacing.hv(3.5, 2.0),
              decoration: BoxDecoration(
                color: AppColors.kPrimary.withValues(alpha: 0.05),
                borderRadius: Spacing.radius(3.0),
                border: Border.all(
                  color: AppColors.kPrimary.withValues(alpha: 0.12),
                  width: 1.2,
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    flex: 9,
                    child: Center(
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Container(
                            width: Spacing.icon(17.0),
                            height: Spacing.icon(17.0),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: RadialGradient(
                                colors: [
                                  AppColors.kPrimary.withValues(alpha: 0.2),
                                  AppColors.kPrimary.withValues(alpha: 0.01),
                                ],
                              ),
                            ),
                          ),
                          Container(
                            width: Spacing.icon(13.5),
                            height: Spacing.icon(13.5),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: AppColors.kbluelight
                                    .withValues(alpha: 0.15),
                                width: 3.5,
                              ),
                            ),
                          ),
                          Container(
                            width: Spacing.icon(13.5),
                            height: Spacing.icon(13.5),
                            padding: const EdgeInsets.all(2.0),
                            child: CircularProgressIndicator(
                              value: 0.72,
                              strokeWidth: 3.5,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                AppColors.kPrimary.withValues(alpha: 0.85),
                              ),
                              backgroundColor: Colors.transparent,
                            ),
                          ),
                          Container(
                            width: Spacing.icon(18.5),
                            height: Spacing.icon(18.5),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color:
                                    AppColors.kPrimary.withValues(alpha: 0.06),
                                width: 1.0,
                              ),
                            ),
                          ),
                          Icon(
                            Icons.explore_rounded,
                            color: AppColors.kPrimary,
                            size: Spacing.icon(6.5),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Spacing.x(3.5),
                  Expanded(
                    flex: 12,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'location.today_traveled'.tr(),
                          style: TextStyle(
                            fontSize: Spacing.font(1.2),
                            color: AppColors.kgrey,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Spacing.y(0.4),
                        Row(
                          textBaseline: TextBaseline.alphabetic,
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          children: [
                            Text(
                              provider.travelDistance.split(' ').first,
                              style: TextStyle(
                                fontSize: Spacing.font(3.0),
                                fontWeight: FontWeight.bold,
                                color: AppColors.kdimblueColor,
                              ),
                            ),
                            Spacing.x(1.0),
                            Text(
                              'Km',
                              style: TextStyle(
                                fontSize: Spacing.font(1.45),
                                fontWeight: FontWeight.bold,
                                color: AppColors.kPrimary,
                              ),
                            ),
                          ],
                        ),
                        Divider(
                          height: Spacing.icon(2.5),
                          thickness: 0.6,
                          color: AppColors.kLighterGreyBorderColor
                              .withValues(alpha: 0.8),
                        ),
                        Text(
                          'location.max_speed'.tr(),
                          style: TextStyle(
                            fontSize: Spacing.font(1.15),
                            color: AppColors.kgrey,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Spacing.y(0.4),
                        Row(
                          children: [
                            Icon(
                              Icons.speed_rounded,
                              size: Spacing.icon(4.5),
                              color: AppColors.kPrimary,
                            ),
                            Spacing.x(1.5),
                            Text(
                              provider.travelMaxSpeed.toLowerCase(),
                              style: TextStyle(
                                fontSize: Spacing.font(1.55),
                                fontWeight: FontWeight.bold,
                                color: AppColors.kdimblueColor,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Spacing.y(1.0),

            if (provider.selectedVehicle != null) ...[
              _FuelAverageCard(device: provider.selectedVehicle!),
              Spacing.y(1.0),
            ],

            // ── Fuel Used + Fuel Cost ──────────────────────────────────────────
            Row(
              children: [
                Expanded(
                  child: TravelSummaryStatCard(
                    icon: Icons.water_drop_rounded,
                    color: AppColors.kbluelight,
                    title: 'Fuel Used',
                    value: provider.travelFuelUsed,
                  ),
                ),
                Spacing.x(2.0),
                Expanded(
                  child: TravelSummaryStatCard(
                    icon: Icons.wallet_rounded,
                    color: AppColors.klightGreenColor,
                    title: 'Fuel Cost',
                    value: provider.travelFuelCost,
                  ),
                ),
              ],
            ),
            Spacing.y(1.0),

            // ── Running Time + Stop Time ───────────────────────────────────────
            Row(
              children: [
                Expanded(
                  child: TravelSummaryStatCard(
                    icon: Icons.timer_rounded,
                    color: AppColors.kParkedColor,
                    title: 'Running Time',
                    value: provider.travelRunningTime,
                  ),
                ),
                Spacing.x(2.0),
                Expanded(
                  child: TravelSummaryStatCard(
                    icon: Icons.stop_circle_rounded,
                    color: AppColors.kRed,
                    title: 'Stop Time',
                    value: provider.travelStopTime,
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}

class _FuelAverageCard extends StatelessWidget {
  final DeviceModel device;

  const _FuelAverageCard({required this.device});

  @override
  Widget build(BuildContext context) {
    final int deviceId = device.id ?? 0;
    final double fuelAvg =
        SharedPreferenceService.instance.getFuelAverage(deviceId);

    return Container(
      width: double.infinity,
      padding: Spacing.hv(4.0, 1.8),
      decoration: BoxDecoration(
        color: AppColors.kWhite,
        borderRadius: Spacing.radius(3.0),
        border: Border.all(
          color: AppColors.kLighterGreyBorderColor.withValues(alpha: 0.5),
          width: 1.2,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                padding: Spacing.all(2.0),
                decoration: BoxDecoration(
                  color: AppColors.kbluelight.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.propane_tank_outlined,
                  color: AppColors.kbluelight,
                  size: Spacing.icon(5.0),
                ),
              ),
              Spacing.x(3.0),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'location.fuel_avg'.tr(args: [fuelAvg.toStringAsFixed(1)]),
                    style: TextStyle(
                      fontSize: Spacing.font(1.4),
                      fontWeight: FontWeight.bold,
                      color: AppColors.kdimblueColor,
                    ),
                  ),
                  Spacing.y(0.2),
                  Builder(builder: (context) {
                    final String rawFuelType =
                        SharedPreferenceService.instance.getFuelType(deviceId);
                    String localizedFuelType = rawFuelType;
                    if (rawFuelType.toLowerCase() == 'petrol')
                      localizedFuelType = 'vehicles.petrol'.tr();
                    if (rawFuelType.toLowerCase() == 'diesel')
                      localizedFuelType = 'vehicles.diesel'.tr();
                    if (rawFuelType.toLowerCase() == 'lpg')
                      localizedFuelType = 'vehicles.lpg'.tr();
                    if (rawFuelType.toLowerCase() == 'cng')
                      localizedFuelType = 'vehicles.cng'.tr();
                    return Text(
                      'location.fuel_type'.tr(args: [localizedFuelType]),
                      style: TextStyle(
                        fontSize: Spacing.font(1.1),
                        color: AppColors.kgrey,
                        fontWeight: FontWeight.w500,
                      ),
                    );
                  }),
                ],
              ),
            ],
          ),
          ElevatedButton(
            onPressed: () => _showFuelSettingsDialog(context, device),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.kbluelight,
              foregroundColor: AppColors.kWhite,
              elevation: 0,
              shape: const StadiumBorder(),
              padding: Spacing.hv(4.5, 1.0),
            ),
            child: Text(
              'location.set'.tr(),
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: Spacing.font(1.35),
              ),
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
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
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
                            Icons.local_gas_station_rounded,
                            color: AppColors.kbluelight,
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
                        if (type == 'Petrol')
                          localizedType = 'vehicles.petrol'.tr();
                        if (type == 'Diesel')
                          localizedType = 'vehicles.diesel'.tr();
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
                                      : selectedFuelType.toLowerCase() ==
                                              'diesel'
                                          ? 'vehicles.diesel'.tr()
                                          : selectedFuelType.toLowerCase() ==
                                                  'lpg'
                                              ? 'vehicles.lpg'.tr()
                                              : selectedFuelType
                                                          .toLowerCase() ==
                                                      'cng'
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
                                  borderRadius: BorderRadius.circular(10)),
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
                                color: AppColors.kBlack,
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
