import 'package:felectronic_triphase/src/triphase_exception.dart';
import 'package:xml/xml.dart';
import 'package:xml/xml_events.dart';

/// A `<param n="...">` of a session document.
final class SessionParameter {
  /// The parameter [name], holding [text] and ending at [end].
  const factory SessionParameter({
    required String name,
    required String text,
    required int end,
  }) = SessionParameter._;

  const SessionParameter._({
    required this.name,
    required this.text,
    required this.end,
  });

  /// Its `n` attribute.
  final String name;

  /// Its content.
  final String text;

  /// Where in the document its closing tag ends.
  final int end;
}

/// Reads the parameters of the session document [xml], in one pass.
///
/// Throws [TriphaseProtocolException] if it is not valid XML.
List<SessionParameter> readSessionParameters(String xml) {
  final parameters = <SessionParameter>[];
  String? name;
  final text = StringBuffer();
  try {
    final events = parseEvents(
      xml,
      validateNesting: true,
      validateDocument: true,
      withLocation: true,
    );
    for (final event in events) {
      switch (event) {
        case XmlStartElementEvent(localName: 'param', :final attributes):
          name = _name(attributes);
          text.clear();
        case XmlTextEvent(:final value) || XmlCDATAEvent(:final value):
          text.write(value);
        case XmlEndElementEvent(localName: 'param', :final stop?)
            when name != null:
          parameters.add(
            SessionParameter(name: name, text: text.toString(), end: stop),
          );
          name = null;
        default:
          break;
      }
    }
  } on XmlException catch (error) {
    throw TriphaseProtocolException(
      'the session document is not valid XML: ${error.message}',
    );
  }
  return parameters;
}

String? _name(List<XmlEventAttribute> attributes) =>
    attributes.where((a) => a.localName == 'n').firstOrNull?.value;
