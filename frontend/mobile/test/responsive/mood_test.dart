import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_app/Chatbot/chatbotScreen.dart';
import 'package:mobile_app/Chatbot/chatbot_service.dart';
import 'package:mobile_app/Chatbot/histroyScreen.dart';
import 'package:mobile_app/Mood%20Journal/journalEntryScreen.dart';
import 'package:mobile_app/Mood%20Journal/moodSelectorScreen.dart';
import 'package:mobile_app/Mood%20Journal/moodStatusScreen.dart';
import 'package:mobile_app/Mood%20Journal/pastJournalEntries.dart';

import 'harness.dart';

void main() {
  screen('mood_selector', () => const MoodSelectorScreen());
  screen('mood_status', () => const MoodStatusScreen());
  screen('mood_status_companion', () => const MoodStatusScreen(isReadOnly: true));
  screen('journal_new', () => const NewJournalEntryPage());
  screen('journal_past', () => const PastJournalEntriesScreen());
  screen('chat_empty', () => const Chatbot());
  screen(
    'chat',
    () => Chatbot(
      existingSession: ChatSession(
        sessionId: 's1',
        title: 'Feeling anxious about the next round of treatment',
        dominantEmotion: 'anxiety',
        messageCount: 5,
        lastMessageAt: null,
      ),
    ),
  );
  screen('chat_history', () => const HistoryScreen());
  screen('chat_history_delete', () => const HistoryScreen(), act: (t) async {
    final f = find.byIcon(Icons.delete_outline);
    if (f.evaluate().isNotEmpty) await t.tap(f.first, warnIfMissed: false);
  });
}
