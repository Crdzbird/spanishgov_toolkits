import 'package:felectronic_triphase/src/triphase_request.dart';
import 'package:felectronic_triphase/src/triphase_response.dart';

/// Performs a request and answers with what came back.
///
/// Answer with the body for any HTTP status, and throw only when the request
/// could not be made at all. The client turns a failed status into a
/// `TriphaseServiceException` that carries the body.
typedef TriphaseTransport =
    Future<TriphaseResponse> Function(TriphaseRequest request);
