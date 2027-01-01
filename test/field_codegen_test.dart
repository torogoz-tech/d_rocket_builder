import 'package:d_rocket_builder/src/orm/type_support.dart';
import 'package:d_rocket_builder/src/rest/emitter.dart';
import 'package:d_rocket_builder/src/rest/parser.dart';
import 'package:test/test.dart';

void main() {
  test(
      'optional query values omit null, retaining enum names and empty strings',
      () {
    final source = emitClient(ParsedClient(
      className: 'RoutesApi',
      baseUrl: 'https://example.invalid',
      classPath: '',
      classHeaders: {},
      classTimeout: null,
      methods: [
        ParsedMethod(
            name: 'rows',
            verb: 'GET',
            path: '/rows',
            methodHeaders: {},
            timeout: null,
            returnType: ParsedReturnType(
                dartType: 'dynamic',
                isVoid: false,
                isDynamic: true,
                isList: false,
                isMap: false),
            parameters: [
              for (final name in ['after', 'status'])
                ParsedParameter(
                    name: name,
                    annotationName: name,
                    kind: ParamKind.query,
                    dartType: name == 'after' ? 'String?' : 'Status?',
                    isRequired: false,
                    isNullable: true,
                    isNamed: true,
                    isEnum: name == 'status'),
            ])
      ],
    ));
    expect(source, contains("if (after != null) 'after': after.toString()"));
    expect(source, contains("if (status != null) 'status': status.name"));
  });

  test('ORM boolean values use a checked switch after the null guard', () {
    final expression = emitOrmRowValue(
        rawExpression: 'raw',
        typeName: 'bool?',
        fieldName: 'active',
        nullable: true);
    expect(expression, contains('raw == null ? null'));
    expect(expression, contains('bool value => value'));
    expect(expression, contains('value == 1 => true'));
    expect(expression, contains('value == 0 => false'));
    expect(expression, contains('throw FormatException'));
  });
}
