import 'dart:typed_data';

const _digits = '0123456789ABCDEF';

/// [bytes] as uppercase hexadecimal, with [separator] between them.
String hexOf(Uint8List bytes, {String separator = ''}) {
  final buffer = StringBuffer();
  for (var i = 0; i < bytes.length; i++) {
    if (i > 0 && separator.isNotEmpty) buffer.write(separator);
    buffer
      ..write(_digits[bytes[i] >> 4])
      ..write(_digits[bytes[i] & 0xF]);
  }
  return buffer.toString();
}
