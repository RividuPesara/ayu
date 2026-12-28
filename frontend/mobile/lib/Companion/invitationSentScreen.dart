import 'package:flutter/material.dart';
import 'package:mobile_app/core/theme/app_typography.dart';
import 'package:mobile_app/Companion/sharingPrivacyScreen.dart';
import 'package:mobile_app/core/localization/app_localizations.dart';
import 'package:mobile_app/core/widgets/responsive.dart';

class InvitationSentScreen extends StatelessWidget {
  final String email;

  const InvitationSentScreen({super.key, required this.email});

  String get _displayName => email.split('@').first;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F5F3),
      body: SafeArea(
        child: FillScroll(
          child: Column(
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 20, 0),
                child: Row(
                  children: [
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: const Color(0xFF4B3425)),
                      ),
                      child: IconButton(
                        padding: EdgeInsets.zero,
                        icon: const Icon(
                          Icons.arrow_back_ios_new,
                          size: 28,
                          color: Color(0xFF4B3425),
                        ),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ),
                    const SizedBox(width: 10),
                  Text(
                    context.t('comp.title'),
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF3A2A22),
                      ),
                    ),
                  ],
                ),
              ),
  
              SizedBox(height: fitHeight(context, 58)),
  
              // Main card
              Stack(
                alignment: Alignment.center,
                children: [
                  Transform.rotate(
                    angle: -0.06,
                    child: Container(
                      width: 280,
                      height: 280,
                      decoration: BoxDecoration(
                        color: const Color(0xFFE8ECDA),
                        borderRadius: BorderRadius.circular(40),
                      ),
                    ),
                  ),
                  Transform.rotate(
                    angle: 0.07,
                    child: Container(
                      width: 280,
                      height: 280,
                      decoration: BoxDecoration(
                        color: const Color(0xFFDDE5D1).withOpacity(0.78),
                        borderRadius: BorderRadius.circular(40),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 36,
                    right: 36,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF6C791),
                        borderRadius: BorderRadius.circular(20),
                      ),
                    child: Text(
                      context.t('compSent.sent'),
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF4B3425),
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                  ),
                  Container(
                    width: 116,
                    height: 116,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Container(
                        width: 58,
                        height: 58,
                        decoration: const BoxDecoration(
                          color: Color(0xFF526640),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.mark_email_read_outlined,
                          color: Colors.white,
                          size: 32,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
  
              SizedBox(height: fitHeight(context, 44)),
  
            Text(
              context.t('compSent.title'),
                style: TextStyle(
                  fontSize: 34,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF2B1C16),
                  letterSpacing: -0.6,
                ),
              ),
  
              const SizedBox(height: 14),
  
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 28),
                child: RichText(
                  textAlign: TextAlign.center,
                  text: TextSpan(
                    style: TextStyle(
                      fontSize: 22,
                      height: 1.45,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF5C4B43),
                    ).merge(context.isSinhala ? urbanist() : null),
                    children: [
                    TextSpan(text: context.t('compSent.body1')),
                      TextSpan(
                        text: email,
                        style: const TextStyle(
                          color: Color(0xFF2B1C16),
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    TextSpan(
                        text:
                          context.t('compSent.body2'),
                      ),
                    ],
                  ),
                ),
              ),
  
              SizedBox(height: fitHeight(context, 44)),
  
              // Pending partner card
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 13),
                child: Container(
                  constraints: const BoxConstraints(minHeight: 74),
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE5EAD7),
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.08),
                        blurRadius: 18,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      const CircleAvatar(
                        radius: 18,
                        backgroundColor: Color(0xFFD6CCBF),
                        child: Icon(
                          Icons.person,
                          color: Color(0xFF4B3425),
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                          Text(
                            context.t('compSent.pending'),
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w900,
                                color: Color(0xFF6C625B),
                                letterSpacing: 0.3,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _displayName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF2B1C16),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 11,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(18),
                        ),
                      child: Text(
                        context.t('comp.awaiting'),
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFF7A736C),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
  
              const SizedBox(height: 20),
            const Spacer(),
  
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 14),
                child: SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF4B3425),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(28),
                      ),
                    ),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const CompanionPrivacyScreen(),
                        ),
                      );
                    },
                  child: Text(
                    context.t('compSent.continue'),
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(height: fitHeight(context, 60)),
            ],
          ),
        ),
      ),
    );
  }
}
