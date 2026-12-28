import 'dart:async';

import 'package:flutter/material.dart';
import 'package:mobile_app/core/localization/server_text.dart';
import 'package:mobile_app/Mood Journal/journalEntryScreen.dart';
import 'package:mobile_app/Mood Journal/mood_journal_service.dart';
import 'package:mobile_app/Mood Journal/pastJournalEntries.dart';
import 'package:mobile_app/companion-dashboard/companion_service.dart';
import 'package:mobile_app/core/theme/app_typography.dart';
import 'package:mobile_app/core/localization/app_localizations.dart';
import 'package:mobile_app/core/widgets/responsive.dart';

class MoodStatusScreen extends StatefulWidget {
  const MoodStatusScreen({super.key, this.isReadOnly = false});

  final bool isReadOnly;

  @override
  State<MoodStatusScreen> createState() => _MoodStatusScreenState();
}

class _MoodStatusScreenState extends State<MoodStatusScreen> {
  bool _isLoading = true;
  String? _error;
  MoodStats? _stats;
  List<MoodHistoryItem> _cachedRecentHistory = const [];
  String _displayStatus = 'Mainly Neutral';
  String _cachedEmotionMessage = '';
  bool _hasCrisis = false;
  bool _recentEntryFlagged = false;

  @override
  void initState() {
    super.initState();
    _initializeAndLoad();
  }

  Future<void> _initializeAndLoad() async {
    if (!widget.isReadOnly) {
      await MoodJournalRepository.instance.ensureInitialized();
      if (!mounted) return;
      setState(() {
        _cachedRecentHistory = MoodJournalRepository.instance.recentHistoryFromCache();
        _displayStatus = MoodJournalRepository.instance.currentStatus;
        _cachedEmotionMessage = MoodJournalRepository.instance.emotionMessage;
      });
    }
    await _loadStatus();
  }

  Future<void> _loadStatus() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      if (widget.isReadOnly) {
        // fetch patient's mood status from companion endpoint
        final data = await CompanionDashboardService.instance.fetchPatientMoodStatus();
        if (!mounted) return;
        setState(() {
          if (data != null) {
            _displayStatus = data.currentStatus;
            _cachedEmotionMessage = data.emotionMessage;
            _hasCrisis = data.hasCrisis;
            _recentEntryFlagged = data.recentEntryFlagged;
          }
        });
      } else {
        final data = await fetchMoodStats();
        MoodJournalRepository.instance.syncFromMoodStats(data);
        if (!mounted) return;
        setState(() {
          _stats = data;
          _displayStatus = data.currentStatus;
          _cachedEmotionMessage = data.emotionMessage;
          _cachedRecentHistory = MoodJournalRepository.instance.recentHistoryFromCache();
        });
      }
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error.toString().replaceFirst('Exception: ', '');
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Color _statusChipColor(String dominantEmotion) {
    final key = dominantEmotion.toLowerCase();
    if (key == 'fragile') {
      return const Color(0xFFFF8A80);
    }
    if (key.contains('positive')) {
      return const Color(0xFFA8D85A);
    }
    if (key.contains('low')) {
      return const Color(0xFFFFB36A);
    }
    return const Color(0xFFD7B8A8);
  }

  @override
  Widget build(BuildContext context) {
    const Color bgYellow = Color(0xFFF1C24C);
    const Color brown = Color(0xFF4B3326);
    const Color whiteSection = Color(0xFFF4F4F4);

    final stats = _stats;
    final String statusText = serverText(context, _displayStatus).toUpperCase();
    final String detailText = widget.isReadOnly && (_hasCrisis || _recentEntryFlagged)
        ? context.t('moodStatus.needSupport')
        : serverText(
            context,
            stats?.emotionMessage ??
                (_cachedEmotionMessage.isNotEmpty
                    ? _cachedEmotionMessage
                    : context.t('moodStatus.keepJournaling')),
          );
    final history = _cachedRecentHistory.isNotEmpty
        ? _cachedRecentHistory
        : (stats?.recentHistory ?? const <MoodHistoryItem>[]);

    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: bgYellow,
      body: SizedBox.expand(
        child: Stack(
          children: [
            // top background image
            Positioned.fill(
              child: Column(
                children: [
                  Expanded(
                    child: Image.asset(
                      'assets/moodjournal.png',
                      fit: BoxFit.cover,
                      width: double.infinity,
                    ),
                  ),
                ],
              ),
            ),
            // bottom white curved section
            Positioned(
              left: 0,
              right: 0,
              bottom: -80,
              child: ClipPath(
                clipper: TopArcClipper(),
                child: Container(
                  height: 80 + fitHeight(context, 570),
                  color: whiteSection,
                ),
              ),
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 12,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 6),
                    // header
                    Row(
                      children: [
                        GestureDetector(
                          onTap: () {
                            if (Navigator.canPop(context)) {
                              Navigator.pop(context);
                            }
                          },
                          child: Container(
                            width: 50,
                            height: 50,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Colors.black87,
                                width: 1,
                              ),
                            ),
                            child: const Center(
                              child: Icon(
                                Icons.chevron_left,
                                size: 32,
                                color: Colors.black87,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Flexible(
                          child: ShrinkToFit(
                            child: Text(
                              context.t('moodSel.title'),
                              style: TextStyle(
                                fontSize: 23,
                                fontWeight: FontWeight.w700,
                                color: Colors.black87,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: fitHeight(context, 100)),
                    Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 30,
                          vertical: 14,
                        ),
                        decoration: BoxDecoration(
                          color: _statusChipColor(_displayStatus),
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: ShrinkToFit(
                          child: Text(
                            statusText,
                            style: TextStyle(
                              fontSize: fitHeight(context, 32, min: 0.7),
                              fontFamily: 'Urbanist',
                            fontFamilyFallback: AppTypography.familyFallback,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 2,
                              color: Colors.black87,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    Center(
                      child: Text(
                        _error ?? detailText,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: fitHeight(context, 27, min: 0.7),
                          height: 1.25,
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                        ),
                      ),
                    ),
                    SizedBox(height: fitHeight(context, 62)),
                    // plus button
                    if (!widget.isReadOnly)
                      Center(
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: () async {
                              await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      const NewJournalEntryPage(),
                                ),
                              );
                              if (!mounted) {
                                return;
                              }
                              setState(() {
                                _cachedRecentHistory = MoodJournalRepository
                                    .instance
                                    .recentHistoryFromCache();
                                _displayStatus =
                                    MoodJournalRepository.instance.currentStatus;
                                _cachedEmotionMessage =
                                    MoodJournalRepository.instance.emotionMessage;
                              });
                              unawaited(_loadStatus());
                            },
                            borderRadius: BorderRadius.circular(30),
                            child: Ink(
                              width: fitHeight(context, 70, min: 0.7),
                              height: fitHeight(context, 70, min: 0.7),
                              decoration: BoxDecoration(
                                color: brown,
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.18),
                                    blurRadius: 12,
                                    offset: const Offset(0, 6),
                                  ),
                                ],
                              ),
                              child: const Icon(
                                Icons.add,
                                color: Colors.white,
                                size: 35,
                              ),
                            ),
                          ),
                        ),
                      ),
                    // stands in for the add button so the title clears the curve
                    if (widget.isReadOnly)
                      SizedBox(height: fitHeight(context, 70, min: 0.7)),
                    const SizedBox(height: 26),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: ShrinkToFit(
                            child: Text(
                              context.t('moodStatus.recentJournals'),
                              style: TextStyle(
                                fontSize: 21,
                                fontWeight: FontWeight.w800,
                                color: brown,
                              ),
                            ),
                          ),
                        ),
                        GestureDetector(
                          onTap: () async {
                            await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => PastJournalEntriesScreen(
                                  isReadOnly: widget.isReadOnly,
                                ),
                              ),
                            );
                            if (!mounted) return;
                            if (!widget.isReadOnly) {
                              setState(() {
                                _cachedRecentHistory = MoodJournalRepository
                                    .instance
                                    .recentHistoryFromCache();
                                _displayStatus =
                                    MoodJournalRepository.instance.currentStatus;
                                _cachedEmotionMessage =
                                    MoodJournalRepository.instance.emotionMessage;
                              });
                              unawaited(_loadStatus());
                            }
                          },
                          child: Text(
                            context.t('moodStatus.viewAll'),
                            style: TextStyle(
                              fontSize: 21,
                              fontWeight: FontWeight.w800,
                              color: brown,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: fitHeight(context, 32)),
                    Expanded(
                      child: widget.isReadOnly
                          ? const SizedBox.shrink()
                          : _buildHistoryList(history),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHistoryList(List<MoodHistoryItem> history) {
    if (_isLoading && history.isEmpty) {
      return _buildHistorySkeleton();
    }

    if (_error != null && history.isEmpty) {
      return Center(
        child: TextButton(onPressed: _loadStatus, child: Text(context.t('common.retry'))),
      );
    }

    if (history.isEmpty) {
      return Center(
        child: Text(
          context.t('moodStatus.noHistory'),
          style: TextStyle(
            color: Color(0xFF4B3326),
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      );
    }

    return ListView.separated(
      padding: EdgeInsets.zero,
      itemCount: history.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final item = history[index];
        return MoodHistoryCard(
          month: item.month,
          day: item.day,
          title: item.title,
          mood: item.mood,
        );
      },
    );
  }

  Widget _buildHistorySkeleton() {
    return ListView.separated(
      padding: EdgeInsets.zero,
      itemCount: 4,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        return Container(
          height: 92,
          decoration: BoxDecoration(
            color: const Color(0xFFEDE6E1),
            borderRadius: BorderRadius.circular(24),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 58,
                decoration: BoxDecoration(
                  color: const Color(0xFFF7F4F2),
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      height: 16,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: const Color(0xFFD9CFC8),
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      height: 12,
                      width: 120,
                      decoration: BoxDecoration(
                        color: const Color(0xFFD9CFC8),
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class MoodHistoryCard extends StatelessWidget {
  final String month;
  final String day;
  final String title;
  final String mood;

  const MoodHistoryCard({
    super.key,
    required this.month,
    required this.day,
    required this.title,
    required this.mood,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 92,
      decoration: BoxDecoration(
        color: const Color(0xFFEFEAE7),
        borderRadius: BorderRadius.circular(24),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 58,
            decoration: BoxDecoration(
              color: const Color(0xFFF7F4F2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: ShrinkToFit(
              alignment: Alignment.center,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    serverText(context, month),
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1,
                      color: Color(0xFFA49C96),
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    day,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF5A4A41),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF4D3D35),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  context.t('moodStatus.moodLabel', {'mood': serverText(context, mood)}),
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF6C5A4F),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class TopArcClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    path.moveTo(0, 90);
    path.quadraticBezierTo(size.width / 2, 0, size.width, 80);
    path.lineTo(size.width, size.height);
    path.lineTo(0, size.height);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}
