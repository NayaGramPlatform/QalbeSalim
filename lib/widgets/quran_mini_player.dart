import 'dart:async';
import 'package:flutter/material.dart';
import '../screens/quran_audio_player_screen.dart';
import '../services/locale_service.dart';
import '../services/native_bridge.dart';
import '../services/quran_audio_service.dart';
import '../theme/qalbe_theme.dart';
import 'islamic_pattern.dart';

/// Blue + White + Cyan Soft-Gradient In-App Audio Notification Bar
/// Appears smoothly whenever Quran recitation is playing or paused.
class QalbeFloatingAudioBar extends StatelessWidget {
  const QalbeFloatingAudioBar({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return ValueListenableBuilder<QuranAudioPlaybackState>(
      valueListenable: QuranAudioService.playbackNotifier,
      builder: (_, pb, __) {
        final visible = pb.isPlaying || pb.isPaused || pb.isLoading;
        if (!visible) return const SizedBox.shrink();

        final progress = pb.durationMs > 0
            ? (pb.positionMs / pb.durationMs).clamp(0.0, 1.0)
            : 0.0;

        return Padding(
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 6),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(18),
              onTap: () {
                QalbeNativeBridge.playSound('click');
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => QuranAudioPlayerScreen(
                      initialSurahNumber: pb.surah,
                      initialAyahNumber: pb.ayah,
                    ),
                  ),
                );
              },
              child: Container(
                padding: const EdgeInsets.fromLTRB(12, 10, 8, 8),
                decoration: BoxDecoration(
                  gradient: isDark
                      ? const LinearGradient(
                          colors: [Color(0xFF0C2A47), Color(0xFF0D3A58)],
                        )
                      : const LinearGradient(
                          colors: [Color(0xFFFFFFFF), Color(0xFFEDF7FF)],
                        ),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: QalbePalette.royalBlue.withValues(alpha: isDark ? 0.55 : 0.28),
                    width: 1.2,
                  ),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x280D47A1),
                      blurRadius: 14,
                      offset: Offset(0, 5),
                    ),
                  ],
                ),
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: IgnorePointer(
                        child: CustomPaint(
                          painter: IslamicGeometricPainter(
                            color: isDark ? const Color(0x34FFFFFF) : const Color(0x160284C7),
                          ),
                        ),
                      ),
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            gradient: QalbePalette.primaryBtnGradient,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            pb.isPlaying ? Icons.graphic_eq_rounded : Icons.headphones_rounded,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${QalbeLocaleService.formatDigits(pb.surah)}. ${QuranAudioService.displaySurahName(pb.surah)} · ${QalbeLocaleService.t('ayah_label')} ${QalbeLocaleService.formatDigits(pb.ayah)}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: qalbeBnStyle(
                                  fontSize: 13.0,
                                  fontWeight: FontWeight.w900,
                                  color: isDark ? Colors.white : QalbePalette.deepSapphire,
                                ),
                              ),
                              Align(
                                alignment: Alignment.centerLeft,
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                    QuranAudioService.currentReciter.displayName,
                                    maxLines: 1,
                                    style: qalbeBnStyle(
                                      fontSize: 11.0,
                                      color: isDark ? QalbePalette.brightCyan : QalbePalette.cyan,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          visualDensity: VisualDensity.compact,
                          onPressed: () {
                            QalbeNativeBridge.playSound('click');
                            if (pb.isPlaying) {
                              unawaited(QuranAudioService.pause());
                            } else {
                              unawaited(QuranAudioService.resume());
                            }
                          },
                          icon: Icon(
                            pb.isPlaying ? Icons.pause_circle_filled_rounded : Icons.play_circle_fill_rounded,
                            color: QalbePalette.royalBlue,
                            size: 30,
                          ),
                        ),
                        IconButton(
                          visualDensity: VisualDensity.compact,
                          onPressed: () {
                            QalbeNativeBridge.playSound('click');
                            unawaited(QuranAudioService.stop());
                          },
                          icon: Icon(
                            Icons.close_rounded,
                            size: 20,
                            color: isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(99),
                      child: LinearProgressIndicator(
                        value: pb.isLoading ? null : progress,
                        minHeight: 3,
                        backgroundColor: QalbePalette.royalBlue.withValues(alpha: 0.14),
                        valueColor: const AlwaysStoppedAnimation(QalbePalette.cyan),
                      ),
                    ),
                  ],
                ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
