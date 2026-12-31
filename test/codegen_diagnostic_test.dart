import 'dart:io';

import 'package:analyzer/dart/analysis/analysis_context_collection.dart';
import 'package:analyzer/dart/analysis/results.dart';
import 'package:d_rocket_builder/d_rocket_builder.dart';
import 'package:test/test.dart';

void main() {
  test('formats actionable codegen context', () {
    const CodegenDiagnostic diagnostic = CodegenDiagnostic(
      filePath: 'lib/models/account.dart',
      line: 12,
      column: 4,
      symbol: 'Account',
      annotation: '@Serializable',
      message: 'Unsupported generic type',
    );

    expect(
      diagnostic.toString(),
      'Unsupported generic type [@Serializable Account at '
      'lib/models/account.dart:12:4]',
    );
  });

  test('derives source location from an analyzed element', () async {
    final Directory directory =
        await Directory.systemTemp.createTemp('d-rocket-codegen-diagnostic-');
    final File source = File('${directory.path}/model.dart');
    await source.writeAsString('''
class Account {
  final String id;

  Account(this.id);
}
''');
    final AnalysisContextCollection collection = AnalysisContextCollection(
      includedPaths: <String>[directory.path],
    );

    try {
      final SomeResolvedUnitResult result = await collection
          .contextFor(source.path)
          .currentSession
          .getResolvedUnit(source.path);
      final ResolvedUnitResult resolved = result as ResolvedUnitResult;
      final CodegenDiagnostic diagnostic = CodegenDiagnostic.fromElement(
        resolved.libraryElement.classes.single,
        annotation: '@Serializable',
        message: 'Invalid model',
      );

      expect(diagnostic.filePath, source.path);
      expect(diagnostic.line, 1);
      expect(diagnostic.column, 7);
      expect(diagnostic.symbol, 'Account');
      expect(
        diagnostic.toString(),
        contains('Invalid model [@Serializable Account at '),
      );
    } finally {
      await collection.dispose();
      await directory.delete(recursive: true);
    }
  });
}
