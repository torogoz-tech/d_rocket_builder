import 'dart:io';

import 'package:analyzer/dart/analysis/analysis_context_collection.dart';
import 'package:analyzer/dart/analysis/results.dart';
import 'package:analyzer/dart/element/element.dart';
import 'package:d_rocket_builder/src/contracts/transport_contract_emitter.dart';
import 'package:d_rocket_builder/src/contracts/transport_contract_collector.dart';
import 'package:d_rocket_builder/src/contracts/transport_contract_source.dart';
import 'package:test/test.dart';

void main() {
  test('emits REST and realtime contracts in deterministic order', () {
    final String output = emitTransportContracts(<TransportContractSource>[
      const TransportContractSource(
        name: 'ZApi',
        kind: 'rest',
        version: '3',
        schema: <String, Object?>{
          'operations': <Object?>[
            <String, Object?>{'name': 'get', 'method': 'GET', 'path': '/z'},
          ],
        },
      ),
      const TransportContractSource(
        name: 'Events',
        kind: 'sse',
        version: '3',
        schema: <String, Object?>{'url': 'https://example.test/events'},
      ),
    ]);

    expect(output.indexOf("name: 'Events'"),
        lessThan(output.indexOf("name: 'ZApi'")));
    expect(output, contains('TransportContractKind.sse'));
    expect(output, contains('TransportContractKind.rest'));
    expect(output, contains('dRocketTransportContracts'));
  });

  test('collector captures SSE and WebSocket annotation metadata', () async {
    final Directory directory =
        await Directory.systemTemp.createTemp('d-rocket-transport-contracts-');
    final File source = File('${directory.path}/clients.dart');
    await source.writeAsString('''
class WebSocketClient {
  const WebSocketClient({
    required this.url,
    this.sendEventNames = const <String>[],
    this.receiveEventNames = const <String>[],
  });
  final String url;
  final List<String> sendEventNames;
  final List<String> receiveEventNames;
}

class SseClient {
  const SseClient({
    required this.url,
    this.receiveEventNames = const <String>[],
  });
  final String url;
  final List<String> receiveEventNames;
}

@WebSocketClient(
  url: 'wss://example.test/events',
  sendEventNames: <String>['send'],
  receiveEventNames: <String>['received'],
)
abstract class EventsClient {}

@SseClient(
  url: 'https://example.test/stream',
  receiveEventNames: <String>['changed'],
)
abstract class StreamClient {}
''');
    final AnalysisContextCollection collection = AnalysisContextCollection(
      includedPaths: <String>[directory.path],
    );
    try {
      final SomeResolvedUnitResult result = await collection
          .contextFor(source.path)
          .currentSession
          .getResolvedUnit(source.path);
      expect(result, isA<ResolvedUnitResult>());
      final LibraryElement library =
          (result as ResolvedUnitResult).libraryElement;
      final List<TransportContractSource> contracts = <TransportContractSource>[
        for (final ClassElement client in library.classes)
          if (collectTransportContract(client)
              case final TransportContractSource contract)
            contract,
      ];

      expect(contracts.map((TransportContractSource value) => value.kind),
          containsAll(<String>['webSocket', 'sse']));
      final TransportContractSource websocket = contracts.firstWhere(
        (TransportContractSource value) => value.kind == 'webSocket',
      );
      expect(websocket.schema['sendEvents'], <String>['send']);
      final TransportContractSource sse = contracts.firstWhere(
        (TransportContractSource value) => value.kind == 'sse',
      );
      expect(sse.schema['receiveEvents'], <String>['changed']);
    } finally {
      await collection.dispose();
      await directory.delete(recursive: true);
    }
  });
}
