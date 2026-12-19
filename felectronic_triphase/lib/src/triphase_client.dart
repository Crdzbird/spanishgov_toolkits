import 'dart:typed_data';

import 'package:felectronic_triphase/src/signature_algorithm.dart';
import 'package:felectronic_triphase/src/signature_format.dart';
import 'package:felectronic_triphase/src/triphase_exchange.dart';
import 'package:felectronic_triphase/src/triphase_requests.dart';
import 'package:felectronic_triphase/src/triphase_transport.dart';

/// Signs [payload] with the private key, under the agreed algorithm.
///
/// This is a whole signature: hash the payload, then sign. Raw RSA over the
/// payload gives one that the service accepts and no verifier does.
typedef Pkcs1Signer = Future<Uint8List> Function(Uint8List payload);

/// The @firma three-phase signing protocol.
///
/// 1. **Pre-sign**: the service is sent the document and the certificate, and
///    answers with a session that holds the bytes to sign.
/// 2. **Sign**: the private key signs those bytes, on the device.
/// 3. **Post-sign**: the service is sent the session with the signature, and
///    builds the CAdES, PAdES or XAdES envelope.
///
/// The private key never leaves the device, but the document does.
class TriphaseClient {
  /// Talks to [serviceUrl] through [transport].
  TriphaseClient({required TriphaseTransport transport, Uri? serviceUrl})
    : _transport = transport,
      serviceUrl = serviceUrl ?? defaultServiceUrl;

  /// The Spanish government's mobile signing service.
  static final Uri defaultServiceUrl = Uri.parse(
    'https://firmamovil-appfactory.redsara.es'
    '/afirma-server-triphase-signer/SignatureService',
  );

  final TriphaseTransport _transport;

  /// Where the service is.
  final Uri serviceUrl;

  /// Runs all three phases and returns the assembled signature.
  ///
  /// [certificateBase64] is the signing certificate, or better its whole chain
  /// as [TriphaseRequests.certificateChain] writes it: the service rejects a
  /// certificate whose issuer it does not know.
  ///
  /// [signPkcs1] is called for each payload in the session, which is usually
  /// one.
  Future<Uint8List> sign({
    required Uint8List document,
    required String certificateBase64,
    required SignatureFormat format,
    required SignatureAlgorithm algorithm,
    required Pkcs1Signer signPkcs1,
    String extraParams = TriphaseRequests.defaultExtraParams,
  }) async {
    final exchange = TriphaseExchange(
      transport: _transport,
      url: serviceUrl,
      fields: TriphaseRequests.common(
        certificateBase64: certificateBase64,
        document: document,
        format: format,
        algorithm: algorithm,
        extraParams: extraParams,
      ),
    );
    final session = await exchange.preSign();
    final signatures = <Uint8List>[];
    for (final payload in session.payloadsToSign) {
      signatures.add(await signPkcs1(payload));
    }
    session.attachSignatures(signatures);
    return await exchange.postSign(session);
  }
}
