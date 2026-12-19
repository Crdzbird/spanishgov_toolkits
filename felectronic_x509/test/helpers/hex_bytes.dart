import 'dart:typed_data';

Uint8List hexBytes(String hex) {
  final clean = hex.replaceAll(RegExp(r'\s'), '');
  final bytes = <int>[];
  for (var i = 0; i < clean.length; i += 2) {
    bytes.add(int.parse(clean.substring(i, i + 2), radix: 16));
  }
  return Uint8List.fromList(bytes);
}
