import 'package:material_ui/material_ui.dart';

import '../models/task.dart';
import '../state/app_state.dart';
import '../theme.dart';
import 'common.dart';

class TasksCard extends StatefulWidget {
  const TasksCard({super.key, required this.state});

  final AppState state;

  @override
  State<TasksCard> createState() => _TasksCardState();
}

class _TasksCardState extends State<TasksCard> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  Priority _priority = Priority.mid;

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  AppState get _state => widget.state;

  List<Task> get _visibleTasks {
    // Salin dulu supaya sort() tidak mengubah urutan asli di state.
    final list = List<Task>.of(_state.tasks);

    final filtered = switch (_state.filter) {
      TaskFilter.all => list,
      TaskFilter.active => list.where((t) => !t.done).toList(),
      TaskFilter.done => list.where((t) => t.done).toList(),
    };

    filtered.sort((a, b) {
      final byDone = (a.done ? 1 : 0) - (b.done ? 1 : 0);
      if (byDone != 0) return byDone;

      final byPriority = a.priority.rank - b.priority.rank;
      if (byPriority != 0) return byPriority;

      return a.createdAt.compareTo(b.createdAt);
    });

    return filtered;
  }

  void _submit() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    _state.addTask(text, _priority);
    _controller.clear();
    _focusNode.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final tasks = _visibleTasks;
    final doneCount = _state.doneTaskCount;

    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const SectionTitle('Tugas'),
              const SizedBox(width: 10),
              Pill(text: '${_state.openTaskCount}'),
              const Spacer(),
            ],
          ),
          const SizedBox(height: 14),
          LayoutBuilder(
            builder: (context, constraints) {
              // Layar sempit (HP 360dp seperti Poco X3 Pro): input diberi satu
              // baris sendiri supaya hint "Tambah tugas..." tidak terpotong.
              // Tombol prioritas & tambah turun ke baris kedua.
              if (constraints.maxWidth < 320) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _input(),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        _priorityButton(),
                        const Spacer(),
                        _addButton(),
                      ],
                    ),
                  ],
                );
              }

              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: _input()),
                  const SizedBox(width: 8),
                  _priorityButton(),
                  const SizedBox(width: 8),
                  _addButton(),
                ],
              );
            },
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              for (final f in TaskFilter.values) ...[
                _filterPill(f),
                const SizedBox(width: 6),
              ],
            ],
          ),
          const SizedBox(height: 12),
          if (tasks.isEmpty) _emptyState() else ...tasks.map(_tile),
          if (doneCount > 0) ...[
            const SizedBox(height: 4),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: _state.clearDone,
                icon: const Icon(Icons.cleaning_services_outlined, size: 16),
                label: Text('Hapus $doneCount yang selesai'),
                style: TextButton.styleFrom(
                  foregroundColor: Colors.white.withValues(alpha: 0.45),
                  textStyle: const TextStyle(fontSize: 12.5),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _input() {
    return TextField(
      controller: _controller,
      focusNode: _focusNode,
      textInputAction: TextInputAction.done,
      onSubmitted: (_) => _submit(),
      style: const TextStyle(fontSize: 14),
      decoration: InputDecoration(
        hintText: 'Tambah tugas...',
        hintStyle: TextStyle(
          color: Colors.white.withValues(alpha: 0.3),
          fontSize: 14,
        ),
        filled: true,
        fillColor: kSurface2,
        isDense: true,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: kBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: kAccent),
        ),
      ),
    );
  }

  Widget _priorityButton() {
    return PopupMenuButton<Priority>(
      tooltip: 'Prioritas',
      initialValue: _priority,
      onSelected: (p) => setState(() => _priority = p),
      color: kSurface2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      itemBuilder: (_) => [
        for (final p in Priority.values)
          PopupMenuItem<Priority>(
            value: p,
            child: Row(
              children: [
                Dot(color: p.color),
                const SizedBox(width: 10),
                Text(p.label, style: const TextStyle(fontSize: 13.5)),
              ],
            ),
          ),
      ],
      child: Container(
        height: 50,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: kSurface2,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: kBorder),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Dot(color: _priority.color),
            const SizedBox(width: 7),
            Text(
              _priority.label,
              style: const TextStyle(fontSize: 13, color: Colors.white),
            ),
            Icon(
              Icons.arrow_drop_down_rounded,
              size: 20,
              color: Colors.white.withValues(alpha: 0.45),
            ),
          ],
        ),
      ),
    );
  }

  Widget _addButton() {
    return SizedBox(
      width: 50,
      height: 50,
      child: Material(
        color: Colors.transparent,
        child: Ink(
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF5F7DFF), Color(0xFF9A6BFF)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(12),
          ),
          child: InkWell(
            onTap: _submit,
            borderRadius: BorderRadius.circular(12),
            child: const Icon(Icons.add_rounded, color: Colors.white),
          ),
        ),
      ),
    );
  }

  Widget _filterPill(TaskFilter f) {
    final selected = _state.filter == f;

    return GestureDetector(
      onTap: () => _state.setFilter(f),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? kSurface2 : Colors.transparent,
          borderRadius: BorderRadius.circular(99),
          border: Border.all(color: selected ? kBorder : Colors.transparent),
        ),
        child: Text(
          f.label,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
            color: selected ? Colors.white : Colors.white.withValues(alpha: 0.45),
          ),
        ),
      ),
    );
  }

  Widget _tile(Task task) {
    final isActive = task.id == _state.activeTaskId;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Dismissible(
        key: ValueKey<String>(task.id),
        direction: DismissDirection.endToStart,
        background: Container(
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.only(right: 18),
          decoration: BoxDecoration(
            color: kDanger.withValues(alpha: 0.18),
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Icon(Icons.delete_outline_rounded, color: kDanger),
        ),
        onDismissed: (_) {
          final removed = _state.deleteTask(task.id);
          if (removed == null) return;

          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                content: const Text('Tugas dihapus'),
                action: SnackBarAction(
                  label: 'Urungkan',
                  onPressed: () => _state.restoreTask(removed),
                ),
              ),
            );
        },
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: task.done ? null : () => _state.setActiveTask(task.id),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: kSurface2,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: isActive ? kAccent : kBorder,
                  width: isActive ? 1.4 : 1,
                ),
                boxShadow: isActive
                    ? [
                        BoxShadow(
                          color: kAccent.withValues(alpha: 0.16),
                          blurRadius: 16,
                        ),
                      ]
                    : null,
              ),
              child: Row(
                children: [
                  _check(task),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          task.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 14.5,
                            height: 1.25,
                            color: task.done
                                ? Colors.white.withValues(alpha: 0.35)
                                : Colors.white,
                            decoration:
                                task.done ? TextDecoration.lineThrough : null,
                            decorationColor:
                                Colors.white.withValues(alpha: 0.35),
                          ),
                        ),
                        const SizedBox(height: 5),
                        Wrap(
                          spacing: 6,
                          runSpacing: 4,
                          children: [
                            Pill(
                              text: task.priority.label,
                              color: task.priority.color,
                            ),
                            if (task.pomodoros > 0)
                              Pill(
                                text: '🍅 ${task.pomodoros}',
                                color: Colors.white.withValues(alpha: 0.5),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Hapus',
                    onPressed: () => _state.deleteTask(task.id),
                    icon: Icon(
                      Icons.close_rounded,
                      size: 16,
                      color: Colors.white.withValues(alpha: 0.3),
                    ),
                    visualDensity: VisualDensity.compact,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _check(Task task) {
    return GestureDetector(
      onTap: () => _state.toggleTask(task.id),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        width: 24,
        height: 24,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: task.done ? kAccent2 : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: task.done ? kAccent2 : Colors.white.withValues(alpha: 0.22),
            width: 1.5,
          ),
        ),
        child: task.done
            ? const Icon(Icons.check_rounded, size: 16, color: Color(0xFF0B0D12))
            : null,
      ),
    );
  }

  Widget _emptyState() {
    final message = switch (_state.filter) {
      TaskFilter.done => 'Belum ada tugas yang selesai.',
      TaskFilter.active => 'Semua tugas sudah selesai. Mantap! 🎉',
      TaskFilter.all => 'Belum ada tugas. Tambah satu, lalu fokus 25 menit.',
    };

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 26, horizontal: 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: kBorder),
        color: Colors.white.withValues(alpha: 0.015),
      ),
      child: Column(
        children: [
          Icon(
            Icons.checklist_rounded,
            size: 26,
            color: Colors.white.withValues(alpha: 0.18),
          ),
          const SizedBox(height: 8),
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              color: Colors.white.withValues(alpha: 0.4),
            ),
          ),
        ],
      ),
    );
  }
}
