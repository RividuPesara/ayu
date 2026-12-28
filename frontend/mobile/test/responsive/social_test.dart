import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_app/Community/communityFeedScreen.dart';
import 'package:mobile_app/Community/createImgPost.dart';
import 'package:mobile_app/Community/createPost.dart';
import 'package:mobile_app/Companion/companionInviteScreen.dart';
import 'package:mobile_app/Companion/invitationSentScreen.dart';
import 'package:mobile_app/Companion/sharingPrivacyScreen.dart';
import 'package:mobile_app/Donation/comingSoon.dart';
import 'package:mobile_app/Donation/docStatusScreen.dart';
import 'package:mobile_app/Donation/uploadDocScreen.dart';
import 'package:mobile_app/companion-dashboard/compDashboard.dart';
import 'package:mobile_app/companion-dashboard/companion_todos_screen.dart';
import 'package:mobile_app/companion-dashboard/companion_tracker_screen.dart';

import 'fixtures.dart';
import 'harness.dart';

void main() {
  screen('community', () => const CommunityScreen());
  screen('community_create', () => const CommunityScreen(), act: (t) async {
    await t.tap(find.byIcon(Icons.add).last, warnIfMissed: false);
  });
  screen('post_text', () => const CreatePostScreen());
  screen('post_image', () => const CreateImgPostScreen());
  for (final (name, status) in [('invite', 'active'), ('waiting', 'pending'), ('new', null)]) {
    screen('companion_$name', () {
      companionStatus = status;
      return const CompanionInviteScreen();
    });
  }
  screen('companion_sent', () => const InvitationSentScreen(email: 'kavindya.wickramasinghe@example.com'));
  screen('companion_privacy', () => const CompanionPrivacyScreen());
  screen('donation_soon', () => const ComingSoonScreen());
  screen('donation_upload', () => const UploadDocumentScreen());
  for (final s in ['pending', 'approved', 'rejected']) {
    screen(
      'donation_$s',
      () => DocumentStatusScreen(
        status: s,
        rejectionReason: s == 'rejected'
            ? 'The document was blurry and the hospital stamp could not be read clearly.'
            : null,
      ),
    );
  }
  screen('companion_dashboard', () => const CompanionDashboard());
  screen('companion_todos', () => const CompanionTodosScreen());
  screen('companion_tracker', () => const CompanionTrackerScreen());
}
