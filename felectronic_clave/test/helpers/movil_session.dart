import 'package:felectronic_clave/felectronic_clave.dart';

const movilSession = ClaveMobileSession(
  token: 'tok',
  verificationCode: '1234',
  document: '12345678Z',
);

const fastPolling = Duration(milliseconds: 1);
