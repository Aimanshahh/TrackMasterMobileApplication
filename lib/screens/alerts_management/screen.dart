import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/providers/alerts_provider.dart';
import 'package:track_master/providers/alerts_management_provider.dart';
import 'package:track_master/models/event_model.dart';
import 'package:track_master/screens/alerts_management/components/alerts_stats.dart';
import 'package:track_master/screens/alerts_management/components/alert_card.dart';
import 'package:track_master/screens/create_edit_alert/screen.dart';
import 'package:track_master/utils/size_config.dart';
import 'package:track_master/utils/spacing.dart';
import 'package:track_master/animations/zoom_tap_widget.dart';
import 'package:track_master/navigations/nav.dart';
import 'package:track_master/animations/list_fade_slide_animation.dart';

class AlertsManagementScreen extends StatefulWidget {
  const AlertsManagementScreen({super.key});

  @override
  State<AlertsManagementScreen> createState() => _AlertsManagementScreenState();
}

class _AlertsManagementScreenState extends State<AlertsManagementScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<AlertsProvider>().fetchEvents();
        context.read<AlertsManagementProvider>().fetchAlerts();
      }
    });
  }

  void _showDeleteDialog(BuildContext context, int eventId) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.kWhite,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          'alerts.delete_alert_log'.tr(),
          style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: AppColors.kBlack,
              fontFamily: 'Mulish'),
        ),
        content: Text(
          'alerts.delete_confirm'.tr(),
          style: const TextStyle(fontFamily: 'Mulish', color: AppColors.kborderGrey),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text('vehicles.cancel'.tr(),
                style: const TextStyle(
                    color: AppColors.kborderGrey,
                    fontWeight: FontWeight.w600,
                    fontFamily: 'Mulish')),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.kPrimary,
              foregroundColor: AppColors.kWhite,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
              elevation: 0,
            ),
            onPressed: () {
              Navigator.of(ctx).pop();
              context.read<AlertsProvider>().deleteEvent(eventId);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                    content: Text('alerts.delete_success'.tr())),
              );
            },
            child: Text('alerts.delete'.tr(),
                style: const TextStyle(
                    fontWeight: FontWeight.bold, fontFamily: 'Mulish')),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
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
                      Icons.arrow_back_ios_new_rounded,
                      color: AppColors.kBlack,
                      size: SizeConfig.s(5.0),
                    ),
                  ),
                ),
              ),
              centerTitle: true,
              toolbarHeight: SizeConfig.h(8.5),
              title: Text(
                'alerts.alerts_management'.tr(),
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
                  child: ZoomTapWidget(
                    onTap: () => Nav.to(const CreateEditAlertScreen()),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppColors.kPrimary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.add_rounded,
                            color: AppColors.kPrimary,
                            size: 16,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'alerts.add'.tr(),
                            style: const TextStyle(
                              color: AppColors.kPrimary,
                              fontWeight: FontWeight.bold,
                              fontSize: 11,
                              fontFamily: 'Mulish',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
          body: Consumer<AlertsProvider>(
            builder: (context, provider, child) {
              if (provider.isLoading && provider.events.isEmpty) {
                return const Center(child: CircularProgressIndicator());
              }

              final events = provider.events;

              return RefreshIndicator(
                onRefresh: () => provider.fetchEvents(),
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: EdgeInsets.symmetric(
                      horizontal: SizeConfig.w(5.0),
                      vertical: SizeConfig.h(1.0)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Render stats matching the layout from screenshot
                      _buildStatsDashboard(events),
                      Spacing.y(2.5),
                      if (events.isEmpty)
                        SizedBox(
                          height: SizeConfig.h(50),
                          child: Center(
                            child: Text(
                              'alerts.no_alerts_log'.tr(),
                              style: const TextStyle(
                                color: AppColors.kgreydark,
                                fontSize: 12,
                                fontFamily: 'Mulish',
                              ),
                            ),
                          ),
                        )
                      else
                        ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: events.length,
                          itemBuilder: (context, index) {
                            final item = events[index];
                            return ListFadeSlideAnimation(
                              index: index,
                              child: AlertCard(
                                event: item,
                                onDelete: () =>
                                    _showDeleteDialog(context, item.id),
                              ),
                            );
                          },
                        ),
                      Spacing.y(5.0),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildStatsDashboard(List<EventModel> events) {
    // Calculate stats dynamically from triggered alerts events
    final int activeAlerts = events.length;
    final int inactiveAlerts = events
        .where(
            (e) => e.message?.toLowerCase().contains("ignition: off") == true)
        .length;
    final int typesCount =
        events.map((e) => e.type ?? 'unknown').toSet().length;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      decoration: BoxDecoration(
        color: AppColors.kWhite,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.kBlack.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(color: AppColors.kLightGreyBorder),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          Expanded(
            child: _buildStatColumn(
              count: activeAlerts.toString(),
              label: 'alerts_management.active_alerts'.tr(),
              color: AppColors.skyBlueColor,
            ),
          ),
          Container(
            width: 1,
            height: 36,
            color: AppColors.kLightGreyBorder,
          ),
          Expanded(
            child: _buildStatColumn(
              count: inactiveAlerts.toString(),
              label: 'alerts_management.inactive'.tr(),
              color: AppColors.kgrey,
            ),
          ),
          Container(
            width: 1,
            height: 36,
            color: AppColors.kLightGreyBorder,
          ),
          Expanded(
            child: _buildStatColumn(
              count: typesCount.toString(),
              label: 'alerts_management.types'.tr(),
              color: AppColors.korangelight,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatColumn({
    required String count,
    required String label,
    required Color color,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          count,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: color,
            fontFamily: 'Mulish',
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label.toUpperCase(),
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 9,
            fontWeight: FontWeight.w700,
            color: AppColors.kgreydark,
            letterSpacing: 0.8,
            fontFamily: 'Mulish',
          ),
        ),
      ],
    );
  }
}
