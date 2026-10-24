import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:track_master/screens/vehicle_summary/components/vehicle_summary_card.dart';
import 'package:track_master/constants/app_colors.dart';

List<Widget> vehicleSummaryCardList() {
  return [
    const Column(
      children: [
        VehicleSummaryCard(
          icon: 'assets/icons/vehicle/parked.png',
          primaryText: '70:40:45',
          secondaryText: 'Parked',
          backgroundColor: AppColors.kRed,
        ),
        VehicleSummaryCard(
          icon: 'assets/icons/vehicle/carr.png',
          primaryText: '11:38:08',
          secondaryText: 'Idle',
          backgroundColor: AppColors.klightYellowColor,
        ),
        VehicleSummaryCard(
          icon: 'assets/icons/vehicle/drive.png',
          primaryText: '70:40:45',
          secondaryText: 'Drive',
          backgroundColor: AppColors.klightGreenColor,
        ),
        VehicleSummaryCard(
          icon: 'assets/icons/logos/stop.png',
          primaryText: '05',
          secondaryText: 'Stop Count',
          backgroundColor: AppColors.kRed,
        ),
      ],
    ),
    const Column(
      children: [
        VehicleSummaryCard(
          icon: 'assets/icons/vehicle/max.png',
          primaryText: '135KM/H',
          secondaryText: 'Max Speed',
          backgroundColor: AppColors.kWhite,
          textColor: AppColors.kBlack,
          iconColor: AppColors.kPrimary,
        ),
        VehicleSummaryCard(
          icon: 'assets/icons/vehicle/avg.png',
          primaryText: '135KM/H',
          secondaryText: 'Average Speed',
          backgroundColor: AppColors.kWhite,
          textColor: AppColors.kBlack,
          iconColor: AppColors.kPrimary,
        ),
        VehicleSummaryCard(
          icon: 'assets/icons/vehicle/fuel.png',
          primaryText: '135KM/H',
          secondaryText: 'Fuel Consumption',
          backgroundColor: AppColors.kWhite,
          textColor: AppColors.kBlack,
          iconColor: AppColors.kPrimary,
        ),
        VehicleSummaryCard(
          icon: 'assets/icons/vehicle/overspeed.png',
          primaryText: '86.5/5\nKM/count',
          secondaryText: 'Overspeed',
          backgroundColor: AppColors.kWhite,
          textColor: AppColors.kBlack,
          iconColor: AppColors.kPrimary,
        ),
      ],
    ),
    const StaggeredGridTile.count(
      crossAxisCellCount: 1,
      mainAxisCellCount: 1,
      child: VehicleSummaryCard(
        icon: 'assets/icons/vehicle/trip.png',
        primaryText: 'Trips',
        isLarge: true,
        secondaryText: '85',
        backgroundColor: AppColors.kWhite,
        textColor: AppColors.kBlack,
        iconColor: AppColors.kPrimary,
      ),
    ),
    const StaggeredGridTile.count(
      crossAxisCellCount: 1,
      mainAxisCellCount: 0.95,
      child: VehicleSummaryCard(
        icon: 'assets/icons/vehicle/distance.png',
        primaryText: 'Distance Travalled',
        isLarge: true,
        secondaryText: '13162454',
        backgroundColor: AppColors.kWhite,
        textColor: AppColors.kBlack,
        iconColor: AppColors.kPrimary,
      ),
    ),
  ];
}
