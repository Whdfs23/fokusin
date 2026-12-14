import 'package:material_ui/material_ui.dart';

import '../state/app_state.dart';
import '../theme.dart';
import 'common.dart';

class StatsCard extends StatelessWidget {
  const StatsCard({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SectionTitle('Hari ini'),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _stat('${state.stats.sessions}', 'sesi fokus', kAccent),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _stat('${state.stats.minutes}', 'menit fokus', kAccent2),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _stat(
                  '${state.stats.tasksDone}',
                  'tugas selesai',
                  const Color(0xFFFFB86C),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _stat(String value, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      decoration: BoxDecoration(
        color: kSurface2,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: kBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 26,
              height: 1.1,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              fontSize: 11.5,
              color: Colors.white.withValues(alpha: 0.42),
            ),
          ),
        ],
      ),
    );
  }
}
