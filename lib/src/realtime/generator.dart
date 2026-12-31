//: codegen for `@WebSocketClient`
// and `@SseClient`. Emits a `_$[ClassName]` that
// extends [IOWebSocketClient] or [HttpSseClient]
// with the URL + headers pre-filled from the
// annotation. The user can then override the
// generated class with their own business
// logic (typed events, etc.) in a separate
// file.

import 'package:analyzer/dart/element/element.dart';
import 'package:analyzer/dart/constant/value.dart';
import 'package:build/build.dart';
import 'package:d_rocket/d_rocket.dart';
import 'package:source_gen/source_gen.dart';
import '../shared/codegen_diagnostic.dart';

///: generator for `@WebSocketClient`.
/// Produces a `_$[ClassName]` that extends
/// [IOWebSocketClient] with the URL + headers
/// baked in.
class WebSocketClientGenerator extends GeneratorForAnnotation<WebSocketClient> {
  const WebSocketClientGenerator();

  @override
  Future<String> generateForAnnotatedElement(
    Element element,
    ConstantReader annotation,
    BuildStep buildStep,
  ) async {
    if (element is! ClassElement) {
      throw InvalidGenerationSourceError(
        formatCodegenDiagnostic(
          element,
          annotation: '@WebSocketClient',
          message: '@WebSocketClient can only be applied to classes.',
        ),
        element: element,
      );
    }
    final String className = element.displayName;
    final String url = annotation.read('url').stringValue;
    final Map<String, String> headers = <String, String>{};
    for (final MapEntry<dynamic, dynamic> entry
        in annotation.read('headers').mapValue.entries) {
      final String? k = entry.key.toStringValue() as String?;
      final String? v = entry.value.toStringValue() as String?;
      if (k != null && v != null) {
        headers[k] = v;
      }
    }
    final String headersLiteral = _headersLiteral(headers);
    final List<String> sendEvents =
        _stringList(annotation.read('sendEventNames'));
    final List<String> receiveEvents =
        _stringList(annotation.read('receiveEventNames'));
    final String typedMethods = _webSocketEventMethods(
      element,
      sendEvents: sendEvents,
      receiveEvents: receiveEvents,
    );
    final String extensionMethods = _webSocketEventMethods(
      element,
      sendEvents: sendEvents,
      receiveEvents: receiveEvents,
      receiver: '(this as _\$\$$className)',
    );
    return '''
class _\$\$$className extends IOWebSocketClient implements $className {
  _\$\$$className() : super();

  ///  (codegen): the URL baked
  /// into the annotation.
  static const String url = ${_q(url)};

  ///  (codegen): the default
  /// headers baked into the annotation.
  static const Map<String, String> headers = $headersLiteral;

  ///  (codegen): connect with the
  /// baked URL + headers.
  Future<void> connectWithDefaults() =>
      connect(Uri.parse(url), headers: headers);

$typedMethods
}

extension ${className}WebSocketEvents on $className {
$extensionMethods
}

${className} register${className}WebSocketClient() =>
    _\$\$$className();
''';
  }
}

///: generator for `@SseClient`.
/// Produces a `_$[ClassName]` that extends
/// [HttpSseClient] with the URL + headers baked in.
class SseClientGenerator extends GeneratorForAnnotation<SseClient> {
  const SseClientGenerator();

  @override
  Future<String> generateForAnnotatedElement(
    Element element,
    ConstantReader annotation,
    BuildStep buildStep,
  ) async {
    if (element is! ClassElement) {
      throw InvalidGenerationSourceError(
        formatCodegenDiagnostic(
          element,
          annotation: '@SseClient',
          message: '@SseClient can only be applied to classes.',
        ),
        element: element,
      );
    }
    final String className = element.displayName;
    final String url = annotation.read('url').stringValue;
    final Map<String, String> headers = <String, String>{};
    for (final MapEntry<dynamic, dynamic> entry
        in annotation.read('headers').mapValue.entries) {
      final String? k = entry.key.toStringValue() as String?;
      final String? v = entry.value.toStringValue() as String?;
      if (k != null && v != null) {
        headers[k] = v;
      }
    }
    final String headersLiteral = _headersLiteral(headers);
    final List<String> receiveEvents =
        _stringList(annotation.read('receiveEventNames'));
    final String typedMethods = _sseEventMethods(
      element,
      receiveEvents: receiveEvents,
    );
    final String extensionMethods = _sseEventMethods(
      element,
      receiveEvents: receiveEvents,
      receiver: '(this as _\$\$$className)',
    );
    return '''
class _\$\$$className extends HttpSseClient implements $className {
  _\$\$$className() : super();

  ///  (codegen): the URL baked
  /// into the annotation.
  static const String url = ${_q(url)};

  ///  (codegen): the default
  /// headers baked into the annotation.
  static const Map<String, String> headers = $headersLiteral;

  ///  (codegen): stream of [SseEvent]s
  /// from the baked URL.
  Stream<SseEvent> connectWithDefaults() =>
      connect(Uri.parse(url), headers: headers);

$typedMethods
}

extension ${className}SseEvents on $className {
$extensionMethods
}

${className} register${className}SseClient() =>
    _\$\$$className();
''';
  }
}

String _q(String s) => "'${s.replaceAll(r'\', r'\\').replaceAll("'", r"\'")}'";

List<String> _stringList(ConstantReader reader) => <String>[
      for (final DartObject value in reader.listValue)
        ConstantReader(value).stringValue,
    ];

String _webSocketEventMethods(
  ClassElement client, {
  required List<String> sendEvents,
  required List<String> receiveEvents,
  String receiver = 'this',
}) {
  final StringBuffer output = StringBuffer();
  for (final String event in <String>{...sendEvents, ...receiveEvents}) {
    if (!_validEventName.hasMatch(event)) {
      throw InvalidGenerationSourceError(
        formatCodegenDiagnostic(
          client,
          annotation: '@WebSocketClient',
          message: 'Realtime event name is invalid: "$event".',
        ),
        element: client,
      );
    }
  }
  _validateGeneratedNames(client, <String>[...sendEvents, ...receiveEvents]);
  for (final String event in sendEvents) {
    final String typeName = _resolveEventType(
      client,
      '${_pascalCase(event)}Event',
      event,
    );
    output.writeln('''
  Future<void> send${_pascalCase(event)}($typeName payload) =>
      $receiver.send(RealtimeEventCodec.encode<$typeName>(${_q(event)}, payload));''');
  }
  for (final String event in receiveEvents) {
    final String typeName = _resolveEventType(
      client,
      '${_pascalCase(event)}Event',
      event,
    );
    output.writeln('''
  Stream<$typeName> on${_pascalCase(event)}() =>
      $receiver.messages
          .where((message) => RealtimeEventCodec.matches(message, ${_q(event)}))
          .map(RealtimeEventCodec.decode<$typeName>)
          .asBroadcastStream();''');
  }
  return output.toString();
}

String _sseEventMethods(
  ClassElement client, {
  required List<String> receiveEvents,
  String receiver = 'this',
}) {
  final StringBuffer output = StringBuffer();
  _validateGeneratedNames(client, receiveEvents);
  for (final String event in receiveEvents) {
    if (!_validEventName.hasMatch(event)) {
      throw InvalidGenerationSourceError(
        formatCodegenDiagnostic(
          client,
          annotation: '@SseClient',
          message: 'Realtime event name is invalid: "$event".',
        ),
        element: client,
      );
    }
    final String typeName = _resolveEventType(
      client,
      '${_pascalCase(event)}Event',
      event,
    );
    output.writeln('''
  Stream<$typeName> on${_pascalCase(event)}() =>
      $receiver.connectWithDefaults().where(
        (message) => RealtimeEventCodec.matchesSse(message, ${_q(event)}),
      ).map(RealtimeEventCodec.decodeSse<$typeName>);''');
  }
  return output.toString();
}

void _validateGeneratedNames(ClassElement client, List<String> events) {
  final Map<String, String> generatedNames = <String, String>{};
  for (final String event in events) {
    final String methodName = 'on${_pascalCase(event)}';
    final String? previous = generatedNames[methodName];
    if (previous != null && previous != event) {
      throw InvalidGenerationSourceError(
        formatCodegenDiagnostic(
          client,
          annotation: '@RealtimeClient',
          message: 'Realtime events "$previous" and "$event" generate the '
              'same method name "$methodName".',
        ),
        element: client,
      );
    }
    generatedNames[methodName] = event;
  }
}

String _resolveEventType(
  ClassElement client,
  String typeName,
  String event,
) {
  if (client.library.classes
      .any((ClassElement item) => item.displayName == typeName)) {
    return typeName;
  }

  final List<LibraryImport> imports =
      client.library.firstFragment.libraryImports;
  final List<LibraryImport> unprefixed = imports
      .where((LibraryImport item) => item.prefix == null)
      .where((LibraryImport item) => item.importedLibrary != null)
      .where(
        (LibraryImport item) => item.importedLibrary!.classes.any(
          (ClassElement value) => value.displayName == typeName,
        ),
      )
      .toList();
  if (unprefixed.length == 1) return typeName;

  final List<LibraryImport> prefixed = imports
      .where((LibraryImport item) => item.prefix != null)
      .where((LibraryImport item) => item.importedLibrary != null)
      .where(
        (LibraryImport item) => item.importedLibrary!.classes.any(
          (ClassElement value) => value.displayName == typeName,
        ),
      )
      .toList();
  if (prefixed.length == 1) {
    return '${prefixed.single.prefix!.element.name}.$typeName';
  }

  if (unprefixed.length > 1 || prefixed.length > 1) {
    throw InvalidGenerationSourceError(
      formatCodegenDiagnostic(
        client,
        annotation: '@RealtimeClient',
        message: 'Realtime event model "$typeName" is ambiguous for event '
            '"$event". Use one import or a single import prefix.',
      ),
      element: client,
    );
  }
  throw InvalidGenerationSourceError(
    formatCodegenDiagnostic(
      client,
      annotation: '@RealtimeClient',
      message: 'No $typeName model was found for realtime event "$event".',
    ),
    element: client,
  );
}

String _pascalCase(String value) => value
    .split(RegExp(r'[^A-Za-z0-9]+'))
    .where((String part) => part.isNotEmpty)
    .map((String part) =>
        '${part.substring(0, 1).toUpperCase()}${part.substring(1)}')
    .join();

final RegExp _validEventName = RegExp(r'^[A-Za-z_][A-Za-z0-9_]*$');

String _headersLiteral(Map<String, String> headers) {
  if (headers.isEmpty) return 'const <String, String>{}';
  final List<String> entries = <String>[
    for (final MapEntry<String, String> e in headers.entries)
      '  ${_q(e.key)}: ${_q(e.value)},',
  ];
  return 'const <String, String>{\n${entries.join('\n')}\n}';
}
