import 'dart:typed_data';

class NinebotFrame {
  const NinebotFrame({required this.source, required this.destination, required this.command, required this.argument, this.payload = const []});
  final int source;
  final int destination;
  final int command;
  final int argument;
  final List<int> payload;

  List<int> toBytes() {
    final data = <int>[source, destination, command, argument, ...payload];
    final checksum = _checksum(payload.length, data);
    return <int>[0x5A, 0xA5, payload.length, ...data, checksum[0], checksum[1]];
  }

  static NinebotFrame parse(Uint8List bytes) {
    if (bytes.length < 9 || bytes[0] != 0x5A || bytes[1] != 0xA5) {
      throw const FormatException('Invalid Ninebot frame header');
    }
    final length = bytes[2];
    final frameLength = length + 9;
    if (bytes.length < frameLength) {
      throw const FormatException('Incomplete Ninebot frame');
    }
    if (bytes.length != frameLength) {
      throw const FormatException('Unexpected trailing bytes');
    }
    final data = bytes.sublist(3, 7 + length);
    final expected = _checksum(length, data);
    if (bytes[7 + length] != expected[0] || bytes[8 + length] != expected[1]) {
      throw const FormatException('Invalid Ninebot frame checksum');
    }
    return NinebotFrame(
      source: data[0],
      destination: data[1],
      command: data[2],
      argument: data[3],
      payload: data.sublist(4),
    );
  }

  static List<int> _checksum(int length, List<int> data) {
    final sum = length + data.fold<int>(0, (value, byte) => value + byte);
    final checksum = (0xFFFF - sum) & 0xFFFF;
    return [checksum & 0xFF, checksum >> 8];
  }
}
