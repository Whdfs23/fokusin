import 'package:flutter_test/flutter_test.dart';
import 'package:fokusin/utils/format.dart';

void main() {
  test('formatClock menghasilkan MM:SS', () {
    expect(formatClock(0), '00:00');
    expect(formatClock(5), '00:05');
    expect(formatClock(65), '01:05');
    expect(formatClock(1500), '25:00');
    expect(formatClock(-3), '00:00');
  });

  test('todayKey berformat YYYY-MM-DD', () {
    expect(RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(todayKey()), isTrue);
  });
}
