import 'dart:typed_data';

import 'package:felectronic_x509/felectronic_x509.dart';
import 'package:test/test.dart';

void main() {
  group('X509Extension', () {
    test('name maps known OIDs', () {
      final ext = X509Extension(
        oid: '2.5.29.15',
        isCritical: true,
        value: Uint8List(0),
      );
      expect(ext.name, 'keyUsage');
    });

    test('name returns raw OID for unknown', () {
      final ext = X509Extension(
        oid: '1.2.3.4.5',
        isCritical: false,
        value: Uint8List(0),
      );
      expect(ext.name, '1.2.3.4.5');
    });

    test('toString includes name and critical', () {
      final ext = X509Extension(
        oid: '2.5.29.19',
        isCritical: false,
        value: Uint8List(0),
      );
      expect(ext.toString(), contains('basicConstraints'));
      expect(ext.toString(), contains('critical=false'));
    });
  });

  group('X509PublicKeyUtil', () {
    test('algorithmName maps RSA', () {
      expect(
        X509PublicKeyUtil.algorithmName('1.2.840.113549.1.1.1'),
        'RSA',
      );
    });

    test('algorithmName maps EC', () {
      expect(
        X509PublicKeyUtil.algorithmName('1.2.840.10045.2.1'),
        'EC',
      );
    });

    test('algorithmName returns OID for unknown', () {
      expect(
        X509PublicKeyUtil.algorithmName('9.9.9'),
        '9.9.9',
      );
    });
  });
}
