import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:track_master/animations/zoom_tap_widget.dart';
import 'package:track_master/animations/list_fade_slide_animation.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/providers/complaint_provider.dart';
import 'package:track_master/screens/register_complaint/components/complaint_type_selector.dart';
import 'package:track_master/screens/register_complaint/components/priority_selector.dart';
import 'package:track_master/screens/register_complaint/components/register_complaint_header.dart';
import 'package:track_master/screens/register_complaint/components/submit_button.dart';
import 'package:track_master/utils/size_config.dart';
import 'package:track_master/utils/spacing.dart';
import 'package:track_master/widgets/text_field/custom_text_field.dart';
import 'package:track_master/navigations/nav.dart';

class RegisterComplaintScreen extends StatelessWidget {
  const RegisterComplaintScreen({super.key});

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
                  // Clear form fields when navigating back
                  context.read<ComplaintProvider>().clearForm();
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
              'complaint.title'.tr(),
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
            child: Consumer<ComplaintProvider>(
              builder: (context, provider, child) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header Subtitle section
                    const ListFadeSlideAnimation(
                      index: 0,
                      child: RegisterComplaintHeader(),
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

                            // 3. Vehicle Number Field
                            CustomTextField(
                              textEditingController: provider.vehicleController,
                              hintText: 'complaint.vehicle_placeholder'.tr(),
                              header: 'complaint.vehicle_number'.tr(),
                              error: provider.vehicleError,
                            ),
                            Spacing.y(2.0),

                            // 4. Complaint Type Bottom Sheet Selector
                            const ComplaintTypeSelector(),
                            Spacing.y(2.0),

                            // 5. Complaint Details TextArea
                            CustomTextField(
                              textEditingController: provider.detailsController,
                              hintText: 'complaint.enter_details'.tr(),
                              header: 'complaint.complaint_details'.tr(),
                              minLines: 4,
                              maxLines: 5,
                              error: provider.detailsError,
                            ),
                            Spacing.y(2.0),

                            // 6. City Field
                            CustomTextField(
                              textEditingController: provider.cityController,
                              hintText: 'complaint.enter_city'.tr(),
                              header: 'complaint.city'.tr(),
                              error: provider.cityError,
                            ),
                            Spacing.y(2.0),

                            // 7. Priority Card Selector
                            const PrioritySelector(),
                            Spacing.y(2.0),

                            // 8. Client Email Address Field
                            CustomTextField(
                              textEditingController: provider.emailController,
                              hintText: 'complaint.enter_email'.tr(),
                              header: 'complaint.email'.tr(),
                              keyboardType: TextInputType.emailAddress,
                              error: provider.emailError,
                            ),
                          ],
                        ),
                      ),
                    ),
                    Spacing.y(3.0),

                    // Submit Button Section
                    const ListFadeSlideAnimation(
                      index: 2,
                      child: ComplaintSubmitButton(),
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
