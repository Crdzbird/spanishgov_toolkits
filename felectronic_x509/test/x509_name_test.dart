import 'package:felectronic_x509/felectronic_x509.dart';
import 'package:test/test.dart';

void main() {
  group('X509Name', () {
    test('distinguishedName formats correctly', () {
      const name = X509Name({
        '2.5.4.3': 'John Doe',
        '2.5.4.10': 'Acme Corp',
        '2.5.4.6': 'ES',
      });
      final dn = name.distinguishedName;
      expect(dn, contains('CN=John Doe'));
      expect(dn, contains('O=Acme Corp'));
      expect(dn, contains('C=ES'));
    });

    test('commonName getter works', () {
      const name = X509Name({'2.5.4.3': 'My CN'});
      expect(name.commonName, 'My CN');
    });

    test('organization getter works', () {
      const name = X509Name({'2.5.4.10': 'My Org'});
      expect(name.organization, 'My Org');
    });

    test('country getter works', () {
      const name = X509Name({'2.5.4.6': 'US'});
      expect(name.country, 'US');
    });

    test('serialNumber getter works', () {
      const name = X509Name({'2.5.4.5': 'ABC123'});
      expect(name.serialNumber, 'ABC123');
    });

    test('email getter works', () {
      const name = X509Name({'1.2.840.113549.1.9.1': 'a@b.com'});
      expect(name.email, 'a@b.com');
    });

    test('missing attributes return empty string', () {
      const name = X509Name(<String, String>{});
      expect(name.commonName, '');
      expect(name.organization, '');
      expect(name.country, '');
      expect(name.serialNumber, '');
      expect(name.email, '');
      expect(name.state, '');
      expect(name.locality, '');
      expect(name.organizationalUnit, '');
    });

    test('equality by attributes', () {
      const a = X509Name({'2.5.4.3': 'X', '2.5.4.6': 'Y'});
      const b = X509Name({'2.5.4.3': 'X', '2.5.4.6': 'Y'});
      const c = X509Name({'2.5.4.3': 'X', '2.5.4.6': 'Z'});
      expect(a, equals(b));
      expect(a, isNot(equals(c)));
      expect(a.hashCode, b.hashCode);
    });

    test('toString returns distinguishedName', () {
      const name = X509Name({'2.5.4.3': 'Test'});
      expect(name.toString(), contains('CN=Test'));
    });
  });
}
