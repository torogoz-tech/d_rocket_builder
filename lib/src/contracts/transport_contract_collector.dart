import 'package:analyzer/dart/constant/value.dart';
import 'package:analyzer/dart/element/element.dart';

import 'transport_contract_source.dart';

/// Collects wire metadata available on a REST or realtime client.
TransportContractSource? collectTransportContract(ClassElement element) {
  final ElementAnnotation? rest = _annotation(element, 'RestClient');
  if (rest != null) {
    final DartObject? value = rest.computeConstantValue();
    return TransportContractSource(
      name: element.displayName,
      kind: 'rest',
      version: '3',
      schema: <String, Object?>{
        'baseUrl': _stringField(value, 'baseUrl'),
        'operations': _operations(element),
      },
    );
  }
  final ElementAnnotation? webSocket = _annotation(element, 'WebSocketClient');
  if (webSocket != null) {
    final DartObject? value = webSocket.computeConstantValue();
    return TransportContractSource(
      name: element.displayName,
      kind: 'webSocket',
      version: '3',
      schema: <String, Object?>{
        'url': _stringField(value, 'url'),
        'sendEvents': _stringListField(value, 'sendEventNames'),
        'receiveEvents': _stringListField(value, 'receiveEventNames'),
      },
    );
  }
  final ElementAnnotation? sse = _annotation(element, 'SseClient');
  if (sse != null) {
    final DartObject? value = sse.computeConstantValue();
    return TransportContractSource(
      name: element.displayName,
      kind: 'sse',
      version: '3',
      schema: <String, Object?>{
        'url': _stringField(value, 'url'),
        'receiveEvents': _stringListField(value, 'receiveEventNames'),
      },
    );
  }
  return null;
}

ElementAnnotation? _annotation(ClassElement element, String name) {
  for (final ElementAnnotation annotation in element.metadata.annotations) {
    if (annotation.element?.displayName == name) return annotation;
  }
  return null;
}

String _stringField(DartObject? value, String name) {
  return value?.getField(name)?.toStringValue() ?? '';
}

List<String> _stringListField(DartObject? value, String name) {
  final List<DartObject>? values = value?.getField(name)?.toListValue();
  return <String>[
    for (final DartObject item in values ?? const <DartObject>[])
      if (item.toStringValue() case final String text) text,
  ];
}

List<Object?> _operations(ClassElement element) {
  const Map<String, String> verbs = <String, String>{
    'HttpGet': 'GET',
    'HttpPost': 'POST',
    'HttpPut': 'PUT',
    'HttpPatch': 'PATCH',
    'HttpDelete': 'DELETE',
    'HttpHead': 'HEAD',
    'HttpOptions': 'OPTIONS',
  };
  final List<Object?> operations = <Object?>[];
  for (final MethodElement method in element.methods) {
    for (final ElementAnnotation annotation in method.metadata.annotations) {
      final String? verb = verbs[annotation.element?.displayName];
      if (verb == null) continue;
      final DartObject? value = annotation.computeConstantValue();
      final DartObject? inherited =
          value?.getField('path') == null ? value?.getField('(super)') : value;
      operations.add(<String, Object?>{
        'name': method.displayName,
        'method': verb,
        'path': inherited?.getField('path')?.toStringValue() ?? '',
      });
    }
  }
  return operations;
}
