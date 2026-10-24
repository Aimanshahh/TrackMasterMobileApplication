import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:track_master/screens/faqs/components/faq_card.dart';

import 'package:track_master/animations/list_fade_slide_animation.dart';

class FaqsList extends StatelessWidget {
  const FaqsList({super.key});

  @override
  Widget build(BuildContext context) {
    final List<Map<String, String>> faqs = [
      {
        'q': 'faqs_screen.q1'.tr(),
        'a': 'faqs_screen.a1'.tr(),
      },
      {
        'q': 'faqs_screen.q2'.tr(),
        'a': 'faqs_screen.a2'.tr(),
      },
      {
        'q': 'faqs_screen.q3'.tr(),
        'a': 'faqs_screen.a3'.tr(),
      },
      {
        'q': 'faqs_screen.q4'.tr(),
        'a': 'faqs_screen.a4'.tr(),
      },
      {
        'q': 'faqs_screen.q5'.tr(),
        'a': 'faqs_screen.a5'.tr(),
      },
    ];

    return Column(
      children: List.generate(faqs.length, (index) {
        final faq = faqs[index];
        return ListFadeSlideAnimation(
          index: index,
          child: FaqCard(
            index: index,
            question: faq['q']!,
            answer: faq['a']!,
          ),
        );
      }),
    );
  }
}
