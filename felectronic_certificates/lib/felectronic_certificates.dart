/// Flutter plugin for the certificates stored on a device.
///
/// Imports, lists, signs with and deletes PKCS#12 certificates in the Android
/// KeyChain or the iOS Keychain.
///
/// ```dart
/// final certificates = await getAllCertificates();
/// final signature = await signWithDefaultCertificate(data);
/// ```
library;

export 'package:felectronic_certificates_platform_interface/felectronic_certificates_platform_interface.dart'
    show
        CertAlreadyExistsError,
        CertImportCancelledError,
        CertIncorrectPasswordError,
        CertKeyUsage,
        CertKeyUsageLabel,
        CertNotFoundError,
        CertNotSelectedError,
        CertSignAlgorithm,
        CertSigningError,
        CertUnknownError,
        CertificateError,
        DeviceCertificate,
        DeviceCertificateParserX,
        DeviceCertificateX,
        X509Certificate,
        X509Extension,
        X509Name,
        X509Parser;

export 'package:felectronic_triphase/felectronic_triphase.dart'
    show
        SignatureFormat,
        TriphaseCodec,
        TriphaseException,
        TriphaseProtocolException,
        TriphaseRequest,
        TriphaseRequests,
        TriphaseResponse,
        TriphaseServiceException,
        TriphaseTransport,
        TriphaseTransportException;

export 'src/advanced_signature.dart';
export 'src/apple_certificates.dart';
export 'src/certificate_operations.dart';
export 'src/certificate_picker.dart';
export 'src/certificate_session.dart';
export 'src/certificate_signing.dart';
