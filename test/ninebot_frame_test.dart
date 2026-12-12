import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:ninebot_companion/protocol/ninebot_frame.dart';

void main() {
  test('builds a documented Ninebot frame with its checksum', () {
    const frame = NinebotFrame(source: 0x3E, destination: 0x20, command: 0x01, argument: 0x10, payload: [0x00]);
    expect(frame.toBytes(), [0x5A, 0xA5, 0x01, 0x3E, 0x20, 0x01, 0x10, 0x00, 0x8F, 0xFF]);
  });

  test('parses a frame and preserves payload', () {
    final frame = NinebotFrame.parse(Uint8List.fromList([0x5A, 0xA5, 0x01, 0x20, 0x3E, 0x01, 0x10, 0xAA, 0xE5, 0xFE]));
    expect(frame.source, 0x20);
    expect(frame.destination, 0x3E);
    expect(frame.payload, [0xAA]);
  });

  test('parses a captured frame with a high checksum byte', () {
    final frame = NinebotFrame.parse(Uint8List.fromList([
      0x5A, 0xA5, 0x06, 0x20, 0x21, 0x64, 0x00,
      0x05, 0x64, 0x00, 0x00, 0x1D, 0x00, 0xCE, 0xFE,
    ]));
    expect(frame.payload, [0x05, 0x64, 0x00, 0x00, 0x1D, 0x00]);
  });

  test('rejects an invalid header', () {
    expect(() => NinebotFrame.parse(Uint8List.fromList([0, 0, 0, 0, 0, 0, 0, 0])), throwsFormatException);
  });

  test('rejects a bad checksum', () {
    final bytes = Uint8List.fromList([0x5A, 0xA5, 0x01, 0x20, 0x3E, 0x01, 0x10, 0xAA, 0xE4, 0xFE]);
    expect(() => NinebotFrame.parse(bytes), throwsFormatException);
  });

  test('rejects trailing bytes after a complete frame', () {
    final bytes = Uint8List.fromList([0x5A, 0xA5, 0x01, 0x20, 0x3E, 0x01, 0x10, 0xAA, 0xFF, 0x00]);
    expect(() => NinebotFrame.parse(bytes), throwsFormatException);
  });
}
