import 'package:analyzer/dart/element/element.dart';

/// Formats actionable source context for a code-generation failure.
class CodegenDiagnostic {
  const CodegenDiagnostic({
    required this.filePath,
    required this.line,
    required this.column,
    required this.symbol,
    required this.annotation,
    required this.message,
  });

  factory CodegenDiagnostic.fromElement(
    Element element, {
    required String annotation,
    required String message,
  }) {
    final fragment = element.firstFragment;
    final libraryFragment = fragment.libraryFragment;
    final location = libraryFragment?.lineInfo.getLocation(
      fragment.nameOffset ?? fragment.offset,
    );
    return CodegenDiagnostic(
      filePath: libraryFragment?.source.fullName ?? '<source>',
      line: location?.lineNumber ?? 0,
      column: location?.columnNumber ?? 0,
      symbol: element.displayName,
      annotation: annotation,
      message: message,
    );
  }

  final String filePath;
  final int line;
  final int column;
  final String symbol;
  final String annotation;
  final String message;

  @override
  String toString() => '$message [$annotation $symbol at '
      '$filePath:$line:$column]';
}

String formatCodegenDiagnostic(
  Element element, {
  required String annotation,
  required String message,
}) =>
    CodegenDiagnostic.fromElement(
      element,
      annotation: annotation,
      message: message,
    ).toString();
