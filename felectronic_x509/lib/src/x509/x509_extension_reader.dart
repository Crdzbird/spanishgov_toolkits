import 'package:felectronic_x509/src/asn1/asn1_reader.dart';
import 'package:felectronic_x509/src/x509/x509_extension.dart';

/// Finds an extension of a certificate and reads it.
mixin X509ExtensionReader {
  /// Certificate extensions.
  List<X509Extension> get extensions;

  /// What [read] makes of the extension [oid], or [missing] if there is none
  /// or it is malformed.
  T readExtension<T>(
    String oid,
    T missing,
    T Function(Asn1Reader value) read,
  ) {
    for (final extension in extensions) {
      if (extension.oid != oid) continue;
      try {
        return read(Asn1Reader(extension.value));
      } on FormatException {
        return missing;
      }
    }
    return missing;
  }
}

/// Calls [read] until [reader] has nothing left.
List<T> readAll<T>(Asn1Reader reader, T Function() read) => [
      for (; reader.hasMore;) read(),
    ];
