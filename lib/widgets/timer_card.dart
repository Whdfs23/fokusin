import 'dart:ui' show FontFeature;

import 'package:flutter/material.dart';

import '../models/task.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../utils/format.dart';
import 'common.dart';

class TimerCard extends StatelessWidget {
  const TimerCard({super.key, required this.state});

  final AppState state;

  int get _every => state.settings.longEvery < 1 ? 1 : state.settings.longEvery;

  Color get _modeColor => switch (state.mode) {
        TimerMode.work => kAccent,
        TimerMode.shortBreak => kAccent2,
        TimerMode.longBreak => const Color(0xFFFFB86C),
      };

  @override
  Widget build(BuildContext context) {
    final totalMs = state.durationFor(state.mode).inMilliseconds.toDouble();
    final leftMs = state.remaining.inMilliseconds.toDouble().clamp(0.0, totalMs);
    final progress = totalMs == 0 ? 0.0 : 1.0 - (leftMs / totalMs);
    final seconds = (state.remaining.inMilliseconds / 1000).ceil();

    final wide = MediaQuery.sizeOf(context).width >= 760;
    final filled = state.cycle % _every;

    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _modeTabs(),
          const SizedBox(height: 22),
          Text(
            formatClock(seconds),
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: wide ? 82 : 66,
              height: 1,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.5,
              color: Colors.white,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 10),
          Text(
            state.mode == TimerMode.work
                ? 'Sesi ${filled + 1} dari $_every sebelum jeda panjang'
                : (state.mode == TimerMode.longBreak
                    ? 'Jeda panjang'
                    : 'Jeda pendek'),
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12.5,
              color: Colors.white.withValues(alpha: 0.42),
            ),
          ),
          const SizedBox(height: 14),
          _dots(filled),
          const SizedBox(height: 20),
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0, end: progress),
              duration: const Duration(milliseconds: 450),
              curve: Curves.easeOut,
              builder: (context, value, _) => LinearProgressIndicator(
                value: value,
                minHeight: 6,
                backgroundColor: Colors.white.withValues(alpha: 0.06),
                valueColor: AlwaysStoppedAnimation<Color>(_modeColor),
              ),
            ),
          ),
          const SizedBox(height: 22),
          Row(
            children: [
              Expanded(flex: 3, child: _primaryButton()),
              const SizedBox(width: 10),
              Expanded(flex: 2, child: _resetButton()),
            ],
          ),
          const SizedBox(height: 16),
          _activeTaskBox(),
          const SizedBox(height: 12),
          Text(
            'Waktu tetap akurat walau aplikasi ditutup sejenak.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 11.5,
              color: Colors.white.withValues(alpha: 0.28),
            ),
          ),
        ],
      ),
    );
  }

  Widget _modeTabs() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: kSurface2,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: kBorder),
      ),
      child: Row(
        children: [
          for (final m in TimerMode.values)
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => state.setMode(m),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  curve: Curves.easeOut,
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    color: state.mode == m ? kAccent : Colors.transparent,
                    borderRadius: BorderRadius.circular(11),
                    boxShadow: state.mode == m
                        ? [
                            BoxShadow(
                              color: kAccent.withValues(alpha: 0.35),
                              blurRadius: 14,
                              offset: const Offset(0, 4),
                            ),
                          ]
                        : null,
                  ),
                  child: Text(
                    m.label,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: state.mode == m
                          ? Colors.white
                          : Colors.white.withValues(alpha: 0.5),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _dots(int filled) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(_every, (i) {
        final on = i < filled;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          margin: const EdgeInsets.symmetric(horizontal: 3.5),
          width: 9,
          height: 9,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: on ? kAccent2 : Colors.white.withValues(alpha: 0.12),
            boxShadow: on
                ? [BoxShadow(color: kAccent2.withValues(alpha: 0.55), blurRadius: 8)]
                : null,
          ),
        );
      }),
    );
  }

  Widget _primaryButton() {
    final isFresh = state.remaining >= state.durationFor(state.mode);
    final label = state.running ? 'Jeda' : (isFresh ? 'Mulai' : 'Lanjut');

    return GradientButton(
      label: label,
      icon: state.running ? Icons.pause_rounded : Icons.play_arrow_rounded,
      colors: state.running
          ? const [Color(0xFFFF9E5E), Color(0xFFFF6B6B)]
          : const [Color(0xFF5F7DFF), Color(0xFF9A6BFF)],
      onTap: state.toggleTimer,
    );
  }

  Widget _resetButton() {
    return OutlinedButton(
      onPressed: state.resetTimer,
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(52),
        foregroundColor: Colors.white.withValues(alpha: 0.8),
        side: const BorderSide(color: kBorder),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
      ),
      child: const Text('Reset'),
    );
  }

  Widget _activeTaskBox() {
    final task = state.activeTask;
    final empty = task == null;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      decoration: BoxDecoration(
        color: kSurface2,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: empty ? kBorder : kAccent.withValues(alpha: 0.55),
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.bolt_rounded,
            size: 18,
            color: empty ? Colors.white.withValues(alpha: 0.22) : kAccent,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'SEDANG DIKERJAKAN',
                  style: TextStyle(
                    fontSize: 10,
                    letterSpacing: 0.9,
                    fontWeight: FontWeight.w700,
                    color: Colors.white.withValues(alpha: 0.32),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  empty ? 'Belum dipilih — klik salah satu tugas' : task.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13.5,
                    color: empty
                        ? Colors.white.withValues(alpha: 0.32)
                        : Colors.white,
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
