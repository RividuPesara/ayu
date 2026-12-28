import 'package:mobile_app/Article/articleRead.dart';
import 'package:mobile_app/Article/articleScreen.dart';
import 'package:mobile_app/Article/article_service.dart';
import 'package:mobile_app/Notification/notification.dart';
import 'package:mobile_app/dashboardScreen.dart';
import 'package:mobile_app/dashboard_cache.dart';
import 'package:mobile_app/editProfile.dart';
import 'package:mobile_app/todoListScreen.dart';
import 'package:mobile_app/videoRecommendations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_app/core/localization/app_localizations.dart';

import 'fixtures.dart';
import 'harness.dart';

void main() {
  screen('dashboard', () {
    DashboardCache.instance
      ..isReady = true
      ..fullName = 'Kavindyamali Perera'
      ..quoteKey = 'quote.buddhist.0';
    return const Dashboard();
  });
  screen('todo', () => const ToDoList());
  screen('todo_add', () => const ToDoList(), act: (t) async {
    await t.tap(find.text(AppLocalizations.tr('todo.addTask')).first, warnIfMissed: false);
  });
  screen('profile', () => const EditProfileScreen());
  screen('videos', () => const DailyRecommendationsScreen());
  screen('articles', () => const ArticleScreen());
  screen(
    'article',
    () => ArticleRead(
      article: ArticleModel(
        id: 'a',
        title: 'Eating well through chemotherapy and the weeks after',
        genre: 'Mental Health',
        author: 'Dr. Tharushi Wickramasinghe',
        thumbnail: '',
        content: '$longText\n\n$longText',
        contentImages: [],
      ),
    ),
  );
  screen('notifications', () => const Notifications(), signedIn: true);
  screen('notifications_empty', () => const Notifications());
}
