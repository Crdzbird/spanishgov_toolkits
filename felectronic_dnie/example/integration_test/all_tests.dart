import 'package:flutter_test/flutter_test.dart';

import 'app_test.dart' as app;
import 'certificates_test.dart' as certificates;
import 'dnie_without_nfc_test.dart' as dnie;

/// Every integration test in one build of the app, for CI.
void main() {
  group('certificates', certificates.main);
  group('dnie', dnie.main);
  group('app', app.main);
}
