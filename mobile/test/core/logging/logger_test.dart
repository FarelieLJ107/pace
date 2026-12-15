import 'package:flutter_test/flutter_test.dart';
import 'package:pace/core/logging/logger.dart';

void main() {
  test('writes when enabled', () {
    final lines = <String>[];
    AppLogger(enabled: true, sink: lines.add).debug('sync started');
    expect(lines, ['[PACE/D] sync started']);
  });

  test('writes nothing when disabled (release builds)', () {
    final lines = <String>[];
    AppLogger(enabled: false, sink: lines.add)
      ..debug('a')
      ..warn('b')
      ..error('c', Exception('x'), StackTrace.current);
    expect(lines, isEmpty);
  });
}
