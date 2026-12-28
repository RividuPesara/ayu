import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_app/Login%20Section/emailVerificationScreen.dart';
import 'package:mobile_app/Login%20Section/forgotPasswordScreen.dart';
import 'package:mobile_app/Login%20Section/forgotPasswordSuccessScreen.dart';
import 'package:mobile_app/Login%20Section/loginScreen.dart';
import 'package:mobile_app/Login%20Section/otpScreen.dart';
import 'package:mobile_app/Login%20Section/privacyPolicy.dart';
import 'package:mobile_app/Login%20Section/signUpScreen.dart';
import 'package:mobile_app/Login%20Section/termsOfServices.dart';
import 'package:mobile_app/core/auth/auth_service.dart';
import 'package:mobile_app/homeScreen.dart';
import 'package:mobile_app/signInScreen.dart';
import 'package:mobile_app/splashScreen.dart';

import 'harness.dart';

void main() {
  screen('splash', () => SplashScreen());
  screen('welcome', () => const WelcomeScreen());
  screen('sign_in', () => const SignInScreen());
  screen('login', () => const LoginScreen());
  screen('login_error', () => const LoginScreen(), act: (t) async {
    await t.ensureVisible(find.byType(ElevatedButton).first);
    await t.tap(find.byType(ElevatedButton).first, warnIfMissed: false);
  });
  screen('sign_up', () => const SignUpScreen());
  screen('forgot', () => const ForgotPasswordScreen());
  screen('forgot_sent', () => const ForgotPasswordSuccessScreen());
  screen('verify_email', () => const EmailVerificationScreen(email: 'kavindya.wickramasinghe@example.com'));
  screen(
    'otp',
    () => OtpScreen(
      session: AuthOtpSession(
        verificationId: 'v',
        flowType: AuthOtpFlowType.enrollPhone,
        destination: '+94 77 123 4567',
        resolver: null,
        displayName: 'Kavindya',
      ),
    ),
  );
  screen('terms', () => TermsOfServiceScreen());
  screen('privacy', () => PrivacyPolicyScreen());
}
