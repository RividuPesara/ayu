import 'package:flutter/material.dart';
import 'package:mobile_app/Connect%20Doctor/paymentScreen.dart';
import 'package:mobile_app/core/localization/app_localizations.dart';
import 'package:mobile_app/core/widgets/responsive.dart';

class CheckoutPage extends StatelessWidget {
  const CheckoutPage({
    super.key,
    required this.doctorName,
    required this.doctorSpecialty,
    required this.doctorUid,
    required this.dateKey,
    required this.dateLabel,
    required this.timeValue,
    required this.timeLabel,
  });

  final String doctorName;
  final String doctorSpecialty;
  final String doctorUid;
  final String dateKey;
  final String dateLabel;
  final String timeValue;
  final String timeLabel;

  @override
  Widget build(BuildContext context) {
    const Color bgColor = Color(0xFFF3F1EF);
    const Color brown = Color(0xFF5A3826);

    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: FillScroll(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: fitHeight(context, 50)),
  
                // Back button
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Color(0xFF4B3425).withOpacity(0.8),
                      width: 1,
                    ),
                  ),
                  child: IconButton(
                    padding: EdgeInsets.zero,
                    icon: const Icon(
                      Icons.arrow_back_ios_new,
                      size: 16,
                      color: brown,
                    ),
                    onPressed: () {
                      Navigator.of(context).maybePop();
                    },
                  ),
                ),
  
                const SizedBox(height: 25),
  
                // Title
              Text(
                context.t('checkout.title'),
                  style: TextStyle(
                    fontSize: 36,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF4B3425),
                    height: 1,
                  ),
                ),
  
                const SizedBox(height: 18),
  
              Text(
                context.t('checkout.subtitle'),
                  style: TextStyle(
                    fontSize: 18,
                    color: Color(0xFF3F3F3F),
                    height: 1.5,
                    fontWeight: FontWeight.w500,
                  ),
                ),
  
                const SizedBox(height: 22),
  
                Divider(color: Colors.grey.shade300, thickness: 1),
  
                const SizedBox(height: 14),
  
              _DetailRow(label: context.t('checkout.doctor'), value: doctorName, boldValue: true),
                const SizedBox(height: 18),
  
              _DetailRow(label: context.t('checkout.speciality'), value: doctorSpecialty),
                const SizedBox(height: 18),
  
              _DetailRow(label: context.t('checkout.date'), value: dateLabel),
                const SizedBox(height: 18),
  
                _DetailRow(label: context.t('checkout.time'), value: timeLabel),
                SizedBox(height: fitHeight(context, 58)),
  
              Text(
                context.t('checkout.paymentDetails'),
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 18),
  
              _DetailRow(
                label: context.t('checkout.doctorFee'),
                  value: 'LKR 1000.00',
                  boldValue: true,
                ),
  
                const SizedBox(height: 18),
  
              _DetailRow(
                label: context.t('checkout.bookingFee'),
                  value: 'LKR 300.00',
                  boldValue: true,
                ),
  
                const SizedBox(height: 9),
  
                Divider(color: Colors.grey.shade400, thickness: 1.5),
  
                const SizedBox(height: 8),
  
                Row(
                  children: [
                  SizedBox(
                      width: 110,
                      child: Text(
                      context.t('checkout.totalFee'),
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF7A7A7A),
                        ),
                      ),
                    ),
                    const Spacer(),
                    const Text(
                      'LKR 1300.00',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF4A3328),
                      ),
                    ),
                  ],
                ),
  
                const SizedBox(height: 12),
  
                Column(
                  children: [
                    Divider(color: Colors.grey.shade400, thickness: 1, height: 0),
                    Divider(color: Colors.grey.shade400, thickness: 1),
                  ],
                ),
  
                const Spacer(),
  
                // Button
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => PaymentScreen(
                            doctorName: doctorName,
                            doctorSpecialty: doctorSpecialty,
                            doctorUid: doctorUid,
                            dateKey: dateKey,
                            dateLabel: dateLabel,
                            timeValue: timeValue,
                            timeLabel: timeLabel,
                          ),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Color(0xFF4B3425),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(28),
                      ),
                    ),
                  child: Text(
                    context.t('checkout.continueToPayment'),
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
  
                SizedBox(height: fitHeight(context, 75)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;
  final bool boldValue;

  const _DetailRow({
    required this.label,
    required this.value,
    this.boldValue = false,
  });

  @override
  Widget build(BuildContext context) {
    const Color textGrey = Color(0xFF7A7A7A);
    const Color darkText = Color(0xFF4B3425);

    return Row(
      children: [
        SizedBox(
          width: 110,
          child: ShrinkToFit(
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 18,
                color: textGrey,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: TextStyle(
              fontSize: 16,
              fontWeight: boldValue ? FontWeight.w700 : FontWeight.w400,
              color: darkText,
            ),
          ),
        ),
      ],
    );
  }
}
