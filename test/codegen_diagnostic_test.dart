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
}
