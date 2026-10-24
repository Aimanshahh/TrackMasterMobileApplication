import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:track_master/animations/zoom_tap_widget.dart';
import 'package:track_master/animations/list_fade_slide_animation.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/providers/buy_tracker_provider.dart';
import 'package:track_master/screens/buy_tracker/components/buy_tracker_header.dart';
import 'package:track_master/screens/buy_tracker/components/vehicle_type_selector.dart';
import 'package:track_master/screens/buy_tracker/components/installation_selector.dart';
import 'package:track_master/screens/buy_tracker/components/submit_button.dart';
import 'package:track_master/utils/size_config.dart';
import 'package:track_master/utils/spacing.dart';
import 'package:track_master/widgets/text_field/custom_text_field.dart';
import 'package:track_master/navigations/nav.dart';

class BuyTrackerScreen extends StatelessWidget {
  const BuyTrackerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: Scaffold(
          backgroundColor: AppColors.kAppBackground,
          appBar: AppBar(
            backgroundColor: AppColors.kAppBackground,
            surfaceTintColor: Colors.transparent,
            shadowColor: Colors.transparent,
            elevation: 0,
            automaticallyImplyLeading: false,
            leading: Center(
              child: ZoomTapWidget(
                onTap: () {
                  context.read<BuyTrackerProvider>().clearForm();
                  Nav.back();
                },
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
              'buy_tracker_screen.title'.tr(),
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppColors.kBlack,
              ),
            ),
          ),
          body: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: EdgeInsets.symmetric(
              horizontal: SizeConfig.w(4.5),
              vertical: SizeConfig.h(1.0),
            ),
            child: Consumer<BuyTrackerProvider>(
              builder: (context, provider, child) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header Subtitle section
                    const ListFadeSlideAnimation(
                      index: 0,
                      child: BuyTrackerHeader(),
                    ),
                    
                    // Card background wrapper for form inputs
                    ListFadeSlideAnimation(
                      index: 1,
                      child: Container(
                        padding: Spacing.hv(4.0, 3.0),
                        decoration: BoxDecoration(
                          color: AppColors.kWhite,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: AppColors.kGrey50.withValues(alpha: .3),
                            width: 1,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.kBlack.withValues(alpha: 0.02),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // 1. Client Name Field
                            CustomTextField(
                              textEditingController: provider.nameController,
                              hintText: 'complaint.enter_name'.tr(),
                              header: 'complaint.client_name'.tr(),
                              error: provider.nameError,
                            ),
                            Spacing.y(2.0),

                            // 2. Mobile Number Field
                            CustomTextField(
                              textEditingController: provider.mobileController,
                              hintText: 'complaint.enter_mobile'.tr(),
                              header: 'complaint.mobile_number'.tr(),
                              keyboardType: TextInputType.phone,
                              error: provider.mobileError,
                            ),
                            Spacing.y(2.0),

                            // 3. City Field
                            CustomTextField(
                              textEditingController: provider.cityController,
                              hintText: 'complaint.enter_city'.tr(),
                              header: 'complaint.city'.tr(),
                              error: provider.cityError,
                            ),
                            Spacing.y(2.0),

                            // 4. Vehicle Type Card Selector
                            const VehicleTypeSelector(),
                            Spacing.y(2.0),

                            // 5. Number of Vehicles Field
                            CustomTextField(
                              textEditingController: provider.numberOfVehiclesController,
                              hintText: 'buy_tracker_screen.enter_num_vehicles'.tr(),
                              header: '${'buy_tracker_screen.num_vehicles'.tr()} *',
                              keyboardType: TextInputType.number,
                              error: provider.numberOfVehiclesError,
                            ),
                            Spacing.y(2.0),

                            // 6. Installation Card Selector
                            const InstallationSelector(),
                            Spacing.y(2.0),

                            // 7. Client Email Address Field
                            CustomTextField(
                              textEditingController: provider.emailController,
                              hintText: 'complaint.enter_email'.tr(),
                              header: 'complaint.email'.tr(),
                              keyboardType: TextInputType.emailAddress,
                              error: provider.emailError,
                            ),
                            Spacing.y(2.0),

                            // 8. Instruction If Any TextField
                            CustomTextField(
                              textEditingController: provider.instructionController,
                              hintText: 'buy_tracker_screen.enter_instruction'.tr(),
                              header: 'buy_tracker_screen.instruction'.tr(),
                              minLines: 3,
                              maxLines: 5,
                            ),
                          ],
                        ),
                      ),
                    ),
                    Spacing.y(3.0),

                    // Submit Button Section
                    const ListFadeSlideAnimation(
                      index: 2,
                      child: BuyTrackerSubmitButton(),
                    ),
                    Spacing.y(5.0),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
