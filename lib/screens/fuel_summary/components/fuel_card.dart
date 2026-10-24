import 'package:flutter/material.dart';
import 'package:track_master/widgets/text/custom_text.dart';
import 'package:track_master/screens/fuel_summary/components/summary_card.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/utils/size_config.dart';
import 'package:track_master/utils/spacing.dart';

class FuelCard extends StatelessWidget {
  final String date;
  final List data;

  const FuelCard({
    super.key,
    required this.date,
    required this.data,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: SizeConfig.screenWidth,
      decoration: BoxDecoration(
        color: AppColors.kWhite,
        borderRadius: Spacing.radius(5.0),
        boxShadow: const [
          BoxShadow(
            color: AppColors.kgrey,
            blurRadius: 0.5,
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Spacing.y(1.25),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset(
                "assets/icons/logos/timer.png",
                height: SizeConfig.h(4.5),
                width: SizeConfig.w(9.0),
              ),
              Spacing.x(0.6),
              Padding(
                padding: Spacing.v(1.25),
                child: CustomTextWidget(
                  text: date,
                  style: const TextStyle(
                    fontSize: 16,
                    color: AppColors.kPrimary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(
            height: SizeConfig.h(24.0),
            child: Center(
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                shrinkWrap: true,
                physics: const BouncingScrollPhysics(),
                itemCount: data.length,
                itemBuilder: (context, index) {
                  final item = data[index];
                  return SummaryCard(
                    icon: item.icon,
                    value: item.value,
                    description: item.description,
                    isToday: item.isToday,
                  );
                },
              ),
            ),
          ),
          Spacing.y(1.0),
        ],
      ),
    );
  }
}
