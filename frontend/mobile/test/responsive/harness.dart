// ignore_for_file: depend_on_referenced_packages, invalid_use_of_visible_for_testing_member
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:firebase_auth_platform_interface/firebase_auth_platform_interface.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_core_platform_interface/test.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/src/google_fonts_base.dart' as gf;
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mobile_app/core/localization/app_locale.dart';
import 'package:mobile_app/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fixtures.dart';

class Phone {
  const Phone(this.width, this.height, {this.top = 36, this.bottom = 24, this.text = 1, this.keyboard = 0});

  final double width;
  final double height;
  final double top;
  final double bottom;
  final double text;
  final double keyboard;

  String get name => '${width.toInt()}x${height.toInt()}${text == 1 ? '' : '@$text'}${keyboard == 0 ? '' : '+keyboard'}';
}

const designPhone = Phone(448, 998);

const phones = [
  Phone(320, 568, top: 24, bottom: 0),
  Phone(360, 640, top: 24, bottom: 48),
  Phone(360, 800),
  Phone(384, 823, bottom: 48),
  Phone(412, 915),
  Phone(430, 932, top: 59, bottom: 34),
  designPhone,
  Phone(480, 1040),
  Phone(360, 640, top: 24, bottom: 48, text: 1.3),
  Phone(412, 915, text: 2),
  Phone(360, 640, top: 24, bottom: 48, keyboard: 260),
  Phone(384, 823, bottom: 48, keyboard: 300),
];

typedef Act = Future<void> Function(WidgetTester tester);

final _shots = Platform.environment['SHOTS'];
final _only = Platform.environment['ONLY'];
final _report = Platform.environment['REPORT'];

class _FakeAuth extends FirebaseAuthPlatform {
  _FakeAuth() : super();

  @override
  UserPlatform? currentUser;

  @override
  FirebaseAuthPlatform delegateFor({required FirebaseApp app}) => this;

  @override
  FirebaseAuthPlatform setInitialValues({
    PigeonUserDetails? currentUser,
    String? languageCode,
  }) => this;

  @override
  Stream<UserPlatform?> authStateChanges() => Stream.value(currentUser);
}

class _FakeFactors extends MultiFactorPlatform {
  _FakeFactors(super.auth);
}

class _FakeUser extends UserPlatform {
  _FakeUser(FirebaseAuthPlatform auth)
    : super(
        auth,
        _FakeFactors(auth),
        PigeonUserDetails(
          userInfo: PigeonUserInfo(uid: 'u1', isAnonymous: false, isEmailVerified: true),
          providerData: [],
        ),
      );
}

class _Fonts implements AssetManifest {
  static const _names = [
    'Thin', 'ExtraLight', 'Light', 'Regular', 'Medium',
    'SemiBold', 'Bold', 'ExtraBold', 'Black',
  ];

  @override
  List<String> listAssets() => [for (final n in _names) 'assets/fonts/Urbanist-$n.ttf'];

  @override
  List<AssetMetadata>? getAssetVariants(String key) => null;
}

final _auth = _FakeAuth();

Future<void> _setUp() async {
  TestWidgetsFlutterBinding.ensureInitialized();
  setupFirebaseCoreMocks();
  await Firebase.initializeApp();
  FirebaseAuthPlatform.instance = _auth;
  gf.assetManifest = _Fonts();

  final manifest = jsonDecode(await rootBundle.loadString('FontManifest.json')) as List;
  for (final entry in manifest.cast<Map<String, dynamic>>()) {
    final loader = FontLoader(entry['family'] as String);
    for (final font in entry['fonts'] as List) {
      loader.addFont(rootBundle.load((font as Map)['asset'] as String));
    }
    await loader.load();
  }
}

Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 200));
  }
  await tester.runAsync(() async {
    for (final e in find.byType(Image).evaluate().toList()) {
      final provider = (e.widget as Image).image;
      if (provider is NetworkImage) continue;
      await precacheImage(provider, e, onError: (_, _) {});
    }
    await Future<void>.delayed(const Duration(milliseconds: 30));
  });
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pump(const Duration(milliseconds: 400));
}

Future<void> _shoot(WidgetTester tester, String dir, String name) async {
  final view = tester.binding.renderViews.first;
  final layer = view.debugLayer! as OffsetLayer;
  await tester.runAsync(() async {
    final image = await layer.toImage(view.paintBounds);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    File('$dir/$name.png')
      ..parent.createSync(recursive: true)
      ..writeAsBytesSync(bytes!.buffer.asUint8List());
    image.dispose();
  });
}

// text outside a scroll view has no way of coming back on screen
List<String> _unreachableText(Phone phone) {
  final out = <String>[];
  for (final e in find.byType(RichText).hitTestable(at: Alignment.center).evaluate()) {
    if (Scrollable.maybeOf(e) != null) continue;
    final box = e.renderObject! as RenderParagraph;
    final rect = MatrixUtils.transformRect(
      box.getTransformTo(null),
      Offset.zero & box.size,
    );
    if (rect.left < -0.5 ||
        rect.right > phone.width + 0.5 ||
        rect.top < -0.5 ||
        rect.bottom > phone.height + 0.5) {
      out.add('offscreen: "${box.text.toPlainText()}" $rect');
    }
  }
  for (final e in find.byType(RichText).evaluate()) {
    if (Scrollable.maybeOf(e) != null) continue;
    final box = e.renderObject! as RenderParagraph;
    final centre = box.localToGlobal(box.size.center(Offset.zero));
    if (centre.dy > phone.height || centre.dy < 0) {
      out.add('offscreen: "${box.text.toPlainText()}" at $centre');
    }
  }
  return out;
}

// at the end of the page nothing may stay behind the system buttons
List<String> _behindButtons(Phone phone) {
  final limit = phone.height - phone.bottom;
  return [
    for (final e in find.byType(RichText).hitTestable().evaluate())
      if (e.renderObject case final RenderParagraph box)
        if (MatrixUtils.transformRect(box.getTransformTo(null), Offset.zero & box.size).bottom > limit + 0.5)
          'behind buttons: "${box.text.toPlainText().split('\n').first}"',
  ];
}

String _describe(FlutterErrorDetails d) {
  final text = d.toDiagnosticsNode(style: DiagnosticsTreeStyle.error).toStringDeep();
  final what = RegExp(r'A Render\w+ overflowed by .*').firstMatch(text)?.group(0) ??
      d.exceptionAsString().split('\n').first;
  final where = RegExp(r'lib/\S*?\.dart:\d+').firstMatch(text)?.group(0);
  return '$what ${where ?? ''}';
}

/// Lays a screen out on every phone and fails if anything does not fit.
void screen(
  String name,
  Widget Function() build, {
  Act? act,
  bool signedIn = false,
  bool scroll = true,
}) {
  if (_only != null && !RegExp(_only!).hasMatch(name)) return;

  setUpAll(_setUp);

  for (final (phone, locale) in [
    for (final locale in AppLocales.supported)
      for (final phone in phones) (phone, locale),
  ]) {
    final shot = '${phone.name}${locale == AppLocales.english ? '' : '-${locale.languageCode}'}';
    testWidgets('$name $shot', (tester) async {
      SharedPreferences.setMockInitialValues({'ayu_notifications_cache': notificationsCache()});
      await tester.runAsync(() => LocaleController.instance.setLocale(locale));
      _auth.currentUser = signedIn ? _FakeUser(_auth) : null;

      tester.view
        ..devicePixelRatio = 1
        ..physicalSize = Size(phone.width, phone.height)
        ..padding = FakeViewPadding(top: phone.top, bottom: phone.keyboard > 0 ? 0 : phone.bottom)
        ..viewInsets = FakeViewPadding(bottom: phone.keyboard)
        ..viewPadding = FakeViewPadding(top: phone.top, bottom: phone.bottom);
      tester.platformDispatcher.textScaleFactorTestValue = phone.text;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearAllTestValues);

      final problems = <String>{};
      final original = FlutterError.onError;
      FlutterError.onError = (d) {
        final line = _describe(d);
        if (line.contains('MissingPluginException') || line.contains('NetworkImage') || line.contains('channel-error')) return;
        problems.add(line);
      };

      Future<void> run() async {
        const app = MyApp();
        await tester.pumpWidget(
          Builder(
            builder: (context) {
              final scope = app.build(context) as LocaleScope;
              final material = (scope.child as AnimatedBuilder).builder(context, null) as MaterialApp;
              return LocaleScope(
                controller: LocaleController.instance,
                child: MaterialApp(
                locale: locale,
                supportedLocales: material.supportedLocales,
                localizationsDelegates: material.localizationsDelegates,
                debugShowCheckedModeBanner: false,
                theme: material.theme,
                builder: material.builder,
                navigatorObservers: [routeObserver],
                home: build(),
                ),
              );
            },
          ),
        );
        await settle(tester);
        if (act != null) {
          await act(tester);
          await settle(tester);
        }
        if (phone.keyboard == 0) problems.addAll(_unreachableText(phone));
        if (_shots != null) await _shoot(tester, _shots!, '$name/$shot');

        if (scroll) {
          final verticals = find.byWidgetPredicate(
            (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
          );
          var moved = false;
          for (final e in verticals.evaluate().toList()) {
            if (!e.mounted) continue;
            final position = ((e as StatefulElement).state as ScrollableState).position;
            for (var i = 0; i < 30 && position.pixels < position.maxScrollExtent; i++) {
              position.jumpTo(
                (position.pixels + position.viewportDimension * .8)
                    .clamp(0, position.maxScrollExtent),
              );
              moved = true;
              await tester.pump(const Duration(milliseconds: 50));
            }
          }
          if (moved && _shots != null) {
            await settle(tester);
            await _shoot(tester, _shots!, '$name/$shot-end');
          }
        }
        if (scroll && phone.keyboard == 0) problems.addAll(_behindButtons(phone));
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(minutes: 5));
      }

      // tests draw blurred shadows as solid shapes unless told not to
      debugDisableShadows = false;
      try {
        final done = Completer<void>();
        // firestore has no backend here, its errors say nothing about layout
        runZonedGuarded(
          () => http
              .runWithClient(run, () => MockClient(respond))
              .then((_) => done.complete()),
          (e, s) {
            if (e is PlatformException || e is MissingPluginException) return;
            if (!done.isCompleted) done.completeError(e, s);
          },
        );
        await done.future;
      } finally {
        debugDisableShadows = true;
        FlutterError.onError = original;
      }

      if (_report != null) {
        for (final p in problems) {
          File(_report!).writeAsStringSync('$name\t$shot\t$p\n', mode: FileMode.append);
        }
      }
      expect(problems, isEmpty);
    });
  }
}
