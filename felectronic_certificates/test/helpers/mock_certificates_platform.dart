import 'package:felectronic_certificates_platform_interface/felectronic_certificates_platform_interface.dart';
import 'package:mocktail/mocktail.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

class MockFelectronicCertificatesPlatform extends Mock
    with MockPlatformInterfaceMixin
    implements FelectronicCertificatesPlatform;
