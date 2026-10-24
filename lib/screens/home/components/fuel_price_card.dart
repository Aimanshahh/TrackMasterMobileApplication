import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:track_master/animations/fade_in_widget.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/models/fuel_price_model.dart';
import 'package:track_master/providers/fuel_price_provider.dart';
import 'package:track_master/screens/home/components/fuel_error_state.dart';
import 'package:track_master/screens/home/components/fuel_loading_skeleton.dart';
import 'package:track_master/utils/size_config.dart';
import 'package:track_master/utils/spacing.dart';
import 'package:track_master/widgets/text/custom_text.dart';

/// Renders a beautiful grid of current fuel rates (Petrol, Diesel, LPG, CNG).
class FuelPriceCard extends StatelessWidget {
  const FuelPriceCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<FuelPriceProvider>(
      builder: (context, provider, child) {
        if (provider.isLoading) {
          return const FuelLoadingSkeleton();
        }

        if (provider.hasError || provider.fuelPrice == null) {
          return FuelErrorState(errorMessage: provider.errorMessage);
        }

        final FuelPriceModel prices = provider.fuelPrice!;

        final List<_FuelItem> items = [
          _FuelItem(
            name: 'vehicles.petrol'.tr(),
            price: prices.petrol,
            icon: Icons.local_gas_station_rounded,
            accentColor: AppColors.referEmailBlue,
          ),
          _FuelItem(
            name: 'vehicles.diesel'.tr(),
            price: prices.diesel,
            icon: Icons.opacity_rounded,
            accentColor: AppColors.korangelight,
          ),
          _FuelItem(
            name: 'vehicles.lpg'.tr(),
            price: prices.lpg,
            icon: Icons.propane_tank_rounded,
            accentColor: AppColors.klightGreenColor,
          ),
          _FuelItem(
            name: 'vehicles.cng'.tr(),
            price: prices.cng,
            icon: Icons.gas_meter_rounded,
            accentColor: AppColors.kPrimary,
          ),
        ];

        return Container(
          padding: Spacing.all(3.5),
          decoration: BoxDecoration(
            color: AppColors.kWhite,
            borderRadius: Spacing.radius(4.0),
            boxShadow: [
              BoxShadow(
                color: AppColors.kBlack.withValues(alpha: 0.03),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
            border: Border.all(
              color: AppColors.kLighterGreyBorderColor.withValues(alpha: 0.5),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: SizeConfig.w(2.0),
                  mainAxisSpacing: SizeConfig.h(2.0),
                  childAspectRatio: 1.45,
                ),
                itemCount: items.length,
                itemBuilder: (context, index) {
                  final item = items[index];
                  return FadeInWidget(
                    delay: index * 80,
                    duration: const Duration(milliseconds: 350),
                    child: Container(
                      padding: Spacing.all(2.5),
                      decoration: BoxDecoration(
                        color: AppColors.kLightGreyBg,
                        borderRadius: Spacing.radius(3.0),
                        border: Border.all(
                          color: AppColors.kLighterGreyBorderColor
                              .withValues(alpha: 0.6),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Container(
                                padding: Spacing.all(1.5),
                                decoration: BoxDecoration(
                                  color:
                                      item.accentColor.withValues(alpha: 0.12),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  item.icon,
                                  color: item.accentColor,
                                  size: Spacing.icon(4.0),
                                ),
                              ),
                              Text(
                                item.name,
                                style: TextStyle(
                                  color: AppColors.kSubtitleColor,
                                  fontSize: Spacing.font(1.35),
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          Text(
                            item.price > 0.0
                                ? 'Rs. ${item.price.toStringAsFixed(2)}'
                                : 'vehicles.coming_soon'.tr(),
                            style: TextStyle(
                              color: AppColors.kBlack,
                              fontSize: item.price > 0.0
                                  ? Spacing.font(2.1)
                                  : Spacing.font(1.5),
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
              if (prices.updatedAt != null && prices.updatedAt!.isNotEmpty) ...[
                Spacing.y(2.5),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.access_time_rounded,
                          size: Spacing.icon(3.5),
                          color: AppColors.kgreydark,
                        ),
                        Spacing.x(1.0),
                        CustomTextWidget(
                          text: '${'vehicles.updated'.tr()} ${prices.updatedAt}',
                          style: TextStyle(
                            fontSize: Spacing.font(1.15),
                            color: AppColors.kgreydark,
                          ),
                        ),
                      ],
                    ),
                    if (prices.source != null && prices.source!.isNotEmpty)
                      CustomTextWidget(
                        text: '${'vehicles.source'.tr()} ${prices.source}',
                        style: TextStyle(
                          fontSize: Spacing.font(1.15),
                          color: AppColors.kgreydark,
                        ),
                      ),
                  ],
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _FuelItem {
  final String name;
  final double price;
  final IconData icon;
  final Color accentColor;

  const _FuelItem({
    required this.name,
    required this.price,
    required this.icon,
    required this.accentColor,
  });
}
