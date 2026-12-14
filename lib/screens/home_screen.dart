import 'package:material_ui/material_ui.dart';

import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/settings_sheet.dart';
import '../widgets/stats_card.dart';
import '../widgets/tasks_card.dart';
import '../widgets/timer_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.state});

  final AppState state;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    widget.state.alert.addListener(_onAlert);
    widget.state.resumeIfNeeded();
  }

  @override
  void dispose() {
    widget.state.alert.removeListener(_onAlert);
    super.dispose();
  }

  /// Menampilkan pesan saat sesi selesai (pengganti notifikasi sistem).
  void _onAlert() {
    final a = widget.state.alert.value;
    if (a == null || !mounted) return;

    widget.state.alert.value = null;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                a.title,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 2),
              Text(
                a.message,
                style: TextStyle(color: Colors.white.withValues(alpha: 0.7)),
              ),
            ],
          ),
          duration: const Duration(seconds: 5),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;

    return ListenableBuilder(
      listenable: state,
      builder: (context, _) {
        final width = MediaQuery.sizeOf(context).width;
        final wide = width >= 900;
        final sidePadding = wide ? 28.0 : 16.0;

        return Scaffold(
          body: Container(
            decoration: kPageBackground,
            child: SafeArea(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1180),
                  child: SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(
                      sidePadding,
                      10,
                      sidePadding,
                      32,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _header(),
                        const SizedBox(height: 18),
                        if (wide)
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(flex: 11, child: TimerCard(state: state)),
                              const SizedBox(width: 18),
                              Expanded(flex: 13, child: TasksCard(state: state)),
                            ],
                          )
                        else ...[
                          TimerCard(state: state),
                          const SizedBox(height: 16),
                          TasksCard(state: state),
                        ],
                        const SizedBox(height: 16),
                        StatsCard(state: state),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _header() {
    return Row(
      children: [
        Container(
          width: 11,
          height: 11,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const LinearGradient(
              colors: [kAccent, Color(0xFFA87BFF)],
            ),
            boxShadow: [
              BoxShadow(color: kAccent.withValues(alpha: 0.7), blurRadius: 14),
            ],
          ),
        ),
        const SizedBox(width: 10),
        const Text(
          'Fokusin',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.2,
          ),
        ),
        const Spacer(),
        IconButton(
          tooltip: 'Pengaturan',
          onPressed: () => showSettingsSheet(context, widget.state),
          icon: const Icon(Icons.settings_outlined),
        ),
      ],
    );
  }
}
