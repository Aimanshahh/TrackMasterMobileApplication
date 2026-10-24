import 'package:flutter/material.dart';
import 'package:track_master/screens/payments/components/custom_plan_card.dart';
import 'package:track_master/constants/app_colors.dart';

class PaymentScreen extends StatelessWidget {
  const PaymentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            CustomPlanCard(
              title: 'BASIC',
              price: '12,999',
              color: AppColors.kgreenLight,
              features: const [
                '24/7 call center support',
                'Jammer security',
                'Real-time monitoring',
                'Theft/Snatch Recovery Assistance',
                'Password Protection',
                'Battery Notification on App/WhatsApp',
                'Geo-Fence Exit Alert on App/WhatsApp',
                'Engine kill on Emergency',
                'Mobile application',
              ],
              onDetailsTap: () {
                debugPrint('Details tapped for BASIC plan');
              },
            ),
            CustomPlanCard(
              title: 'STANDARD',
              price: '17,999',
              color: AppColors.korangelight,
              features: const [
                '24/7 call center support',
                'Jammer security',
                "Round the clock real time monitoring",
                "Theft/Snatch Recovery Assistance",
                "Password Protection",
                "Battery Notification on Call & App/whatsapp",
                "Geo-Fence Exit Alert on Call & App/ whatsapp",
                "Engine kill on Mobile App & call center",
                'Mobile application with multiple access',
                'Navigation Assistance',
                'Web access',
                'SMS and Whatsapp Alerts',
                'Reports on Request',
              ],
              onDetailsTap: () {
                debugPrint('Details tapped for STANDARD plan');
              },
            ),
            CustomPlanCard(
              title: 'PRO',
              price: '25,999',
              color: AppColors.kbluelight,
              features: const [
                '24/7 call center support',
                'Jammer security',
                'Real-time monitoring',
                'Round the clock real time monitoring',
                'Theft/Snatch Recovery Assistance',
                'Password Protection',
                'Battery Notification on Call & App/whatsapp',
                'Geo-Fence Exit Alert on App/WhatsApp',
                'Engine kill on Mobile App & call center',
                'Mobile application with multiple access',
                'Navigation Assistance',
                'Web access',
                'SMS and Whatsapp Alerts',
                'Reports on Request',
                'Notifications on Email',
                'Voice communication(One way/Two way)',
                'Advance Locator'
              ],
              onDetailsTap: () {
                debugPrint('Details tapped for PRO plan');
              },
            ),
          ],
        ),
      ),
    );
  }
}
