import 'dart:convert';

import 'package:http/http.dart' as http;

String _day([int offset = 0]) {
  final d = DateTime.now().add(Duration(days: offset));
  return '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
}

String? companionStatus = 'active';

const longText =
    'Some days are heavier than others, but talking to people who understand '
    'has helped me far more than I expected when all of this started.';

Map<String, dynamic> appointment(String id, String status) => {
  'id': id,
  'doctor_name': 'Dr. Tharushi Wickramasinghe',
  'doctor_specialty': 'Medical Oncologist',
  'date_key': _day(3),
  'time': '09:30',
  'status': status,
  'type': 'consultation',
  'zoom_meeting_id': '812 3456 7890',
  'zoom_passcode': 'a1b2c3',
  'zoom_join_url': 'https://zoom.us/j/81234567890?pwd=abcdefghijklmnopqrstuvwxyz',
  'prescription_url': 'https://example.com/p.pdf',
  'prescription_filename': 'prescription_tharushi_wickramasinghe_december.pdf',
  'documentation_url': 'https://example.com/d.pdf',
  'documentation_filename': 'consultation_notes.pdf',
};

const _moodStatus = {
  'current_status': 'Mainly Anxious',
  'composite_status': 'Mainly Anxious',
  'emotion_message': 'You have been carrying a lot lately. Be gentle with yourself today.',
  'active_days_count': 128,
  'journal_streak': 12,
  'has_crisis': false,
  'recent_history': [
    {'month': 'DEC', 'day': '27', 'title': 'A long day at the hospital with mum', 'mood': 'ANXIOUS'},
    {'month': 'DEC', 'day': '26', 'title': 'Quiet morning', 'mood': 'HAPPY'},
    {'month': 'DEC', 'day': '25', 'title': 'Family visit', 'mood': 'NORMAL'},
  ],
};

Map<String, dynamic> _entry(int i) => {
  'entry_id': 'e$i',
  'title': i.isEven ? 'A long day at the hospital with mum' : 'Quiet morning',
  'content': '$longText $longText',
  'user_mood': ['Happy', 'Sad', 'Normal', 'Anxiety'][i % 4],
  'ai_mood': 'Sad',
  'is_mismatch': i == 1,
  'entry_date': '2026-12-${20 + i}T09:00:00',
};

Map<String, dynamic> _post(int i, String type) => {
  'id': 'p$i',
  'type': type,
  'authorName': i.isEven ? 'Kavindya Wickramasinghe Arachchige' : 'Nimal',
  'authorHandle': '@kavindya.wickramasinghe',
  'createdAt': {'seconds': 1798000000},
  'text': longText,
  'caption': longText,
  'title': 'What I learned in my first month of treatment',
  'content': longText,
  'status': ['approved', 'pending', 'rejected'][i % 3],
  'likeCount': 1284,
  'commentCount': 312,
};

String notificationsCache() => jsonEncode([
  for (var i = 0; i < 6; i++)
    {
      'dedupeKey': 'n$i',
      'title': 'Time to take your Methotrexate capsule',
      'subtitle': 'Scheduled for 08:00 PM. Remember to take it with food and water.',
      'type': ['medication', 'mood', 'task', 'companion', 'appointment', 'community'][i],
      'isRead': i.isOdd,
      'createdAt': '${_day(-i ~/ 2)}T08:00:00',
    },
]);

final Map<String, Object Function(Uri)> _routes = {
  r'/articles$': (_) => {
    'articles': [
      for (final g in ['Nutrition', 'Mental Health', 'Treatment', 'Lifestyle'])
        {
          'id': g,
          'title': 'Eating well through chemotherapy and the weeks after',
          'genre': g,
          'author': 'Dr. Tharushi Wickramasinghe',
          'content': '$longText\n\n$longText',
        },
    ],
  },
  r'/community/posts/[^/]+/comments$': (_) => [
    for (var i = 0; i < 3; i++)
      {'id': 'c$i', 'authorName': 'Kavindya Wickramasinghe Arachchige', 'text': longText},
  ],
  r'/community/posts(/mine)?$': (_) => [
    _post(0, 'text'),
    _post(1, 'image'),
    _post(2, 'article'),
  ],
  r'/doctors$': (_) => [
    for (var i = 0; i < 5; i++)
      {
        'uid': 'd$i',
        'full_name': 'Dr. Tharushi Wickramasinghe',
        'specialty': ['Medical Oncologist', 'Psychiatrist', 'Radiation Oncologist'][i % 3],
        'phone': '+94 77 123 4567',
        'email': 'tharushi.wickramasinghe@example.com',
      },
  ],
  r'/appointments/slots$': (_) => {
    'timezone': 'Asia/Colombo',
    'dates': [
      for (var d = 0; d < 7; d++)
        {
          'date_key': _day(d + 1),
          'day': '${20 + d}',
          'weekday': ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'][d],
          'times': [
            for (final t in ['09:00', '09:30', '10:00', '10:30', '11:00', '14:30'])
              {'time': t, 'available': t != '10:00'},
          ],
        },
    ],
  },
  r'/appointments/my$': (_) => [
    appointment('a1', 'upcoming'),
    appointment('a2', 'overdue'),
    appointment('a3', 'done'),
  ],
  r'/tracker/schedule$': (_) => {
    'items': [
      for (final (i, s) in ['taken', 'pending', 'missed', 'taken', 'pending'].indexed)
        {
          'medication_id': 'm$i',
          'name': i.isEven ? 'Methotrexate sodium 2.5mg' : 'Panadol',
          'type': 'Capsule',
          'scheduled_time': '23:5$i',
          'status': s,
        },
    ],
  },
  r'/tasks$': (u) => [
    for (var i = 0; i < 4; i++)
      {
        'task_id': 't$i',
        'title': i.isEven
            ? 'Call the clinic about the blood test results from Tuesday'
            : 'Short walk',
        'date_key': _day(),
        'time': '23:5$i',
        'is_done': i == 3,
      },
  ],
  r'/patient/profile$': (_) => {
    'uid': 'u1',
    'full_name': 'Kavindya Wickramasinghe',
    'email': 'kavindya.wickramasinghe@example.com',
    'phone': '+94 77 123 4567',
  },
  r'/companion/status$': (_) => companionStatus == null ? {'has_companion': false} : {
    'has_companion': true,
    'companion': {
      'uid': 'c1',
      'email': 'kavindya.wickramasinghe@example.com',
      'name': 'Kavindya Wickramasinghe',
      'status': companionStatus,
    },
  },
  r'/companion/privacy$': (_) => {
    'mood_journal': true,
    'todo_list': true,
    'tracking': true,
    'doctor_appointments': true,
  },
  r'/companion/patient-mood-status$': (_) => _moodStatus,
  r'/journal/status$': (_) => _moodStatus,
  r'/journal/entries/page$': (_) => {
    'entries': [for (var i = 0; i < 4; i++) _entry(i)],
    'has_more': true,
    'next_cursor': 'x',
  },
  r'/journal/entries/[^/]+$': (_) => _entry(0),
  r'/chatbot/sessions$': (_) => [
    for (var i = 0; i < 6; i++)
      {
        'session_id': 's$i',
        'title': 'Feeling anxious about the next round of treatment',
        'dominant_emotion': ['anxiety', 'sadness', 'neutral'][i % 3],
        'message_count': 24,
        'last_message_at': '2026-12-2${i}T09:00:00',
      },
  ],
  r'/chatbot/sessions/[^/]+/messages$': (_) => [
    for (var i = 0; i < 5; i++)
      {'message_id': 'm$i', 'role': i.isEven ? 'patient' : 'assistant', 'content': longText},
  ],
  r'/videos/recommendations$': (_) => {
    'items': [
      for (var i = 0; i < 4; i++)
        {
          'video_id': 'v$i',
          'title': 'Ten minute guided breathing for anxious evenings',
          'channel': 'Mindful Healing Sri Lanka',
          'url': 'https://example.com',
          'tags': ['breathing', 'anxiety', 'sleep'],
          'view_count': 128400,
        },
    ],
  },
};

Future<http.Response> respond(http.Request request) async {
  for (final e in _routes.entries) {
    if (RegExp(e.key).hasMatch(request.url.path)) {
      return http.Response(
        jsonEncode(e.value(request.url)),
        200,
        headers: {'content-type': 'application/json; charset=utf-8'},
      );
    }
  }
  return http.Response('{"detail":"not found"}', 404);
}
