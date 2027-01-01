import 'dart:convert';

import 'package:analyzer/dart/element/type.dart' show DartType;

/// Returns whether [type] is an exact-decimal value object.
///
/// d_rocket deliberately does not assume a storage representation for
/// arbitrary Decimal/BigDecimal packages. Those values must be converted to
/// one of the supported SQLite representations by the application.
bool isDecimalValueObject(DartType type) {
  final String name = type.element?.name ?? '';
  return name == 'Decimal' || name == 'BigDecimal';
}

/// Error text shared by ORM and serializer code generation.
String decimalConverterError(String fieldName, String typeName) =>
    'Field $fieldName uses $typeName, but d_rocket has no implicit exact '
    'decimal storage contract. Use double/num for approximate values, or '
    'provide an explicit converter that maps the value to String, int, or '
    'double before serialization and persistence.';

/// Returns the source-level type name while preserving nullability.
String dartTypeName(DartType type) => type.toString();

/// Returns a type name suitable for a Dart `Type` literal.
String nonNullableTypeName(String typeName) => typeName.endsWith('?')
    ? typeName.substring(0, typeName.length - 1)
    : typeName;

/// Emits the value conversion used by generated ORM `fromRow` closures.
String emitOrmRowValue({
  required String rawExpression,
  required String typeName,
  required String fieldName,
  required bool nullable,
  bool isEnum = false,
  String? unknownEnumValue,
}) {
  final String baseTypeName = nonNullableTypeName(typeName);
  final String unknownEnumExpression = unknownEnumValue == null
      ? "throw StateError('Unknown value for $fieldName: ' "
          "+ $rawExpression.toString())"
      : '$baseTypeName.values.byName(${jsonEncode(unknownEnumValue)})';
  final String enumExpression =
      '$baseTypeName.values.firstWhere((candidate) => '
      'candidate.name == ($rawExpression as String), '
      'orElse: () => $unknownEnumExpression)';
  final String dateExpression =
      '($rawExpression is DateTime ? $rawExpression as DateTime : '
      'DateTime.parse($rawExpression as String))';

  final String valueExpression = switch (baseTypeName) {
    _ when isEnum => enumExpression,
    'DateTime' => dateExpression,
    'int' => 'Serializer.decodeInt($rawExpression)',
    'double' => '($rawExpression as num).toDouble()',
    'num' => '$rawExpression as num',
    'bool' => '(switch ($rawExpression) {'
        'bool value => value, int value when value == 1 => true, '
        'int value when value == 0 => false, '
        "_ => throw FormatException('Invalid boolean column $fieldName')})",
    _ => '$rawExpression as $baseTypeName',
  };

  if (nullable) {
    return '($rawExpression == null ? null : $valueExpression)';
  }

  final String? legacyFallback = switch (baseTypeName) {
    'String' => "''",
    'int' => '0',
    'double' => '0.0',
    'bool' => 'false',
    _ => null,
  };
  if (legacyFallback != null) {
    return '($rawExpression == null ? $legacyFallback : $valueExpression)';
  }

  return '($rawExpression == null '
      '? throw StateError(\'Column $fieldName is NULL but the Dart field is '
      'non-nullable\') '
      ': $valueExpression)';
}

/// Emits the value conversion used by generated ORM `readColumn` closures.
String emitOrmSqlValue({
  required String fieldExpression,
  required String typeName,
  required bool nullable,
  bool isEnum = false,
}) {
  final String baseTypeName = nonNullableTypeName(typeName);
  if (isEnum) {
    return nullable
        ? '$fieldExpression == null ? null : ($fieldExpression)!.name'
        : '($fieldExpression).name';
  }
  if (baseTypeName != 'DateTime') return fieldExpression;
  final String converted = '($fieldExpression as DateTime).toIso8601String()';
  return nullable ? '$fieldExpression == null ? null : $converted' : converted;
}
