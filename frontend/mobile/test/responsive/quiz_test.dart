import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_app/Login%20Section/onboardingQuiz.dart';

import 'harness.dart';

void main() {
  const pages = ['intro', 'dob', 'gender', 'interest', 'mood', 'religion', 'medical'];
  for (final (i, name) in pages.indexed) {
    screen('quiz_$i$name', () => const Quiz(), act: (t) async {
      t.widget<PageView>(find.byType(PageView).first).controller!.jumpToPage(i);
    });
  }
}
