import 'package:flutter/material.dart';
import 'package:mobile_app/core/theme/app_typography.dart';
import 'package:lottie/lottie.dart';
import 'package:mobile_app/Login Section/loginScreen.dart';
import 'package:mobile_app/core/localization/app_localizations.dart';
import 'package:mobile_app/core/widgets/responsive.dart';


class ForgotPasswordSuccessScreen extends StatelessWidget {
  const ForgotPasswordSuccessScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F2EF),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: FillScroll(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 30),
  
                Row(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.brown),
                      ),
                      child: IconButton(
                        icon: const Icon(Icons.arrow_back),
                        onPressed: () {
                          Navigator.pop(context);
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                  Text(
                    context.t('forgot.title'),
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF4B3425),
                      ),
                    ),
                  ],
                ),
  
                SizedBox(height: fitHeight(context, 80)),
  
                // Title Text
              Center(
                  child: Text(
                  context.t('forgotSuccess.sent'),
                    style: TextStyle(
                      fontSize: 27,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF4B3425),
                    ),
                  ),
                ),
  
                const SizedBox(height: 10),
  
              Center(
                  child: Text(
                  context.t('forgotSuccess.body'),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.black54,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
  
                const SizedBox(height: 20),
  
                // Lottie Animation
                Center(
                  child: Lottie.asset(
                    'assets/rocket.json',
                    height: 260,
                    fit: BoxFit.contain,
                  ),
                ),
  
                const SizedBox(height: 15),
  
                // Sign In Button
                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF4B3425),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                    ),
                    onPressed: () {
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const LoginScreen(),
                        ),
                            (route) => false,
                      );
                    },
                  child: Text(
                    context.t('forgotSuccess.signIn'),
                      style: TextStyle(
                        fontSize: 20,
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
  
                const SizedBox(height: 25),
  
                // Resend
                Center(
                  child: RichText(
                  text: TextSpan(
                    text: context.t('forgotSuccess.noLink'),
                      style: TextStyle(
                        color: Colors.black54,
                        fontSize: 16,
                        fontWeight: FontWeight.w400,
                      ).merge(context.isSinhala ? urbanist() : null),
                      children: [
                        TextSpan(
                        text: context.t('forgotSuccess.resend'),
                          style: TextStyle(
                            color: Color(0xFFFF6A3D),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
  
                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }
}