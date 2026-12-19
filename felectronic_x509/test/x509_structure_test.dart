import 'package:felectronic_x509/felectronic_x509.dart';
import 'package:test/test.dart';

import 'helpers/der.dart';

void main() {
  test('extensions are found after the unique identifiers', () {
    for (final tags in [
      [0x81],
      [0x82],
      [0x81, 0x82],
      [0xA1, 0xA2],
    ]) {
      final parsed = X509Parser.fromDer(
        certificate(
          beforeExtensions: [
            for (final tag in tags)
              der(tag, [
                [0, 1, 2],
              ]),
          ],
        ),
      );
      expect(parsed.keyUsage, ['digitalSignature']);
    }
  });

  test('a repeated attribute keeps every value, in order', () {
    final subject = X509Parser.fromDer(
      certificate(subject: [attribute(11, 'One'), attribute(11, 'Two')]),
    ).subject;

    expect(subject.values('2.5.4.11'), ['One', 'Two']);
    expect(subject.organizationalUnit, 'Two');
    expect(subject.distinguishedName, 'OU=One, OU=Two');
  });

  test('equal names have equal hash codes, whatever their order', () {
    const a = X509Name({'2.5.4.3': 'A', '2.5.4.6': 'ES'});
    const b = X509Name({'2.5.4.6': 'ES', '2.5.4.3': 'A'});
    expect(a, b);
    expect(a.hashCode, b.hashCode);
    expect(a, isNot(const X509Name({'2.5.4.3': 'A'})));
  });

  test('a PEM with several certificates gives the first', () {
    final first = X509Parser.fromDer(certificate(subject: [attribute(3, 'A')]));
    final second =
        X509Parser.fromDer(certificate(subject: [attribute(3, 'B')]));
    final chain = 'Bag Attributes\n${first.pem}\n${second.pem}\n';
    expect(X509Parser.fromPem(chain).subject.commonName, 'A');
  });

  test('the size of an RSA key does not count its sign padding', () {
    int size(List<int> modulus) => X509PublicKeyUtil.keySize(
          algorithmOid: '1.2.840.113549.1.1.1',
          keyBytes: der(0x30, [
            der(Asn1Tag.integer, [modulus]),
          ]),
        );
    expect(size([0, 0xC5, 0xAF]), 16);
    expect(size([0x7F, 0xFF]), 15);
  });
}
