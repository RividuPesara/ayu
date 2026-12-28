import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_app/Connect%20Doctor/appointment_service.dart';
import 'package:mobile_app/Connect%20Doctor/checkoutScreen.dart';
import 'package:mobile_app/Connect%20Doctor/currentAppointments.dart';
import 'package:mobile_app/Connect%20Doctor/detailDoctorScreen.dart';
import 'package:mobile_app/Connect%20Doctor/docAppointmentScreen.dart';
import 'package:mobile_app/Connect%20Doctor/mySessions.dart';
import 'package:mobile_app/Connect%20Doctor/paymentScreen.dart';
import 'package:mobile_app/Tracker/trackerScreen.dart';

import 'fixtures.dart';
import 'harness.dart';

const _name = 'Dr. Tharushi Wickramasinghe';

void main() {
  screen('doctors', () => const DoctorAppointmentScreen());
  screen(
    'doctor',
    () => const DetailDoctorPage(
      doctorName: _name,
      doctorSpecialty: 'Medical Oncologist',
      doctorUid: 'd1',
      doctorAvatarUrl: '',
    ),
  );
  screen(
    'checkout',
    () => const CheckoutPage(
      doctorName: _name,
      doctorSpecialty: 'Medical Oncologist',
      doctorUid: 'd1',
      dateKey: '2026-12-30',
      dateLabel: 'Wednesday, 30 December 2026',
      timeValue: '09:30',
      timeLabel: '09:30 AM',
    ),
  );
  screen(
    'payment',
    () => const PaymentScreen(
      doctorName: _name,
      doctorSpecialty: 'Medical Oncologist',
      doctorUid: 'd1',
      dateKey: '2026-12-30',
      dateLabel: 'Wednesday, 30 December 2026',
      timeValue: '09:30',
      timeLabel: '09:30 AM',
    ),
  );
  screen('sessions', () => const MyAppointmentScreen());
  screen(
    'appointment',
    () => AppointmentDetailScreen(
      appointment: MobileAppointment.fromJson(appointment('a1', 'upcoming')),
    ),
  );
  screen('tracker', () => const TrackerScreen());
  screen('tracker_companion', () => const TrackerScreen(isReadOnly: true));
  for (final tab in ['Taken ', 'Missed ']) {
    screen('tracker_${tab.trim().toLowerCase()}', () => const TrackerScreen(), act: (t) async {
      await t.tap(find.textContaining(tab, skipOffstage: false).first, warnIfMissed: false);
    });
  }
  screen('tracker_add', () => const TrackerScreen(), act: (t) async {
    await t.tap(find.byIcon(Icons.add).last, warnIfMissed: false);
  });
}
