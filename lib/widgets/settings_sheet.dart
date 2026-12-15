import 'package:material_ui/material_ui.dart';

import '../state/app_state.dart';
import '../theme.dart';

Future<void> showSettingsSheet(BuildContext context, AppState state) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: kSurface,
    barrierColor: Colors.black.withValues(alpha: 0.6),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => SettingsSheet(state: state),
  );
}

class SettingsSheet extends StatelessWidget {
  const SettingsSheet({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: state,
      builder: (context, _) {
        final s = state.settings;

        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: SafeArea(
            top: false,
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 42,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(99),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'Pengaturan',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 18),
                  _slider(
                    context,
                    title: 'Durasi fokus',
                    value: s.work,
                    min: 5,
                    max: 90,
                    step: 5,
                    unit: 'menit',
                    onChanged: (v) => state.updateSettings(s.copyWith(work: v)),
                  ),
                  _slider(
                    context,
                    title: 'Jeda pendek',
                    value: s.shortBreak,
                    min: 1,
                    max: 30,
                    step: 1,
                    unit: 'menit',
                    onChanged: (v) =>
                        state.updateSettings(s.copyWith(shortBreak: v)),
                  ),
                  _slider(
                    context,
                    title: 'Jeda panjang',
                    value: s.longBreak,
                    min: 5,
                    max: 60,
                    step: 5,
                    unit: 'menit',
                    onChanged: (v) =>
                        state.updateSettings(s.copyWith(longBreak: v)),
                  ),
                  _slider(
                    context,
                    title: 'Jeda panjang setiap',
                    value: s.longEvery,
                    min: 2,
                    max: 8,
                    step: 1,
                    unit: 'sesi',
                    onChanged: (v) =>
                        state.updateSettings(s.copyWith(longEvery: v)),
                  ),
                  const SizedBox(height: 6),
                  _switchTile(
                    'Mulai otomatis sesi berikutnya',
                    s.autoStart,
                    (v) => state.updateSettings(s.copyWith(autoStart: v)),
                  ),
                  _switchTile(
                    'Bunyi bel saat sesi selesai',
                    s.sound,
                    (v) => state.updateSettings(s.copyWith(sound: v)),
                  ),
                  _switchTile(
                    'Getar saat sesi selesai',
                    s.vibrate,
                    (v) => state.updateSettings(s.copyWith(vibrate: v)),
                  ),
                  _switchTile(
                    'Notifikasi sistem (walau app ditutup)',
                    s.systemNotify,
                    (v) => state.updateSettings(s.copyWith(systemNotify: v)),
                  ),
                  const SizedBox(height: 18),
                  TextButton.icon(
                    onPressed: () => _confirmReset(context),
                    icon: const Icon(Icons.delete_sweep_outlined, size: 18),
                    label: const Text('Hapus semua data'),
                    style: TextButton.styleFrom(
                      foregroundColor: kDanger,
                      alignment: Alignment.centerLeft,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _slider(
    BuildContext context, {
    required String title,
    required int value,
    required int min,
    required int max,
    required int step,
    required String unit,
    required ValueChanged<int> onChanged,
  }) {
    final divisions = ((max - min) / step).round();

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 13.5,
                  color: Colors.white.withValues(alpha: 0.75),
                ),
              ),
              const Spacer(),
              Text(
                '$value $unit',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: kAccent,
                ),
              ),
            ],
          ),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              trackHeight: 4,
              overlayShape: const RoundSliderOverlayShape(overlayRadius: 16),
            ),
            child: Slider(
              value: value.toDouble(),
              min: min.toDouble(),
              max: max.toDouble(),
              divisions: divisions,
              activeColor: kAccent,
              inactiveColor: Colors.white.withValues(alpha: 0.1),
              onChanged: (v) => onChanged(v.round()),
            ),
          ),
        ],
      ),
    );
  }

  Widget _switchTile(String title, bool value, ValueChanged<bool> onChanged) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                fontSize: 13.5,
                color: Colors.white.withValues(alpha: 0.75),
              ),
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeTrackColor: kAccent,
          ),
        ],
      ),
    );
  }

  Future<void> _confirmReset(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: kSurface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text('Hapus semua data?'),
        content: const Text(
          'Semua tugas, statistik, dan pengaturan akan kembali ke awal.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Hapus', style: TextStyle(color: kDanger)),
          ),
        ],
      ),
    );

    if (ok == true) {
      await state.resetAll();
      if (context.mounted) Navigator.of(context).pop();
    }
  }
}
