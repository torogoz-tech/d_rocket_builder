import 'package:analyzer/dart/element/element.dart';
import 'package:build/build.dart';
import 'package:d_rocket/d_rocket.dart';
import 'package:d_rocket_builder/src/rest/emitter.dart';
import 'package:d_rocket_builder/src/rest/parser.dart';
import 'package:source_gen/source_gen.dart';
import '../shared/codegen_diagnostic.dart';

/// Main generator for `@RestClient`: emits a `_$ClassName`
/// implementation for the annotated abstract class.
///
/// The code generator now lives in `d_rocket_builder` and emits imports from
/// `package:d_rocket/d_rocket.dart`, which re-exports `@RestClient`, `@Route`,
/// `@HttpGet` and the other REST annotations.
class RestClientGenerator extends GeneratorForAnnotation<RestClient> {
  const RestClientGenerator();

  @override
  Future<String> generateForAnnotatedElement(
    Element element,
    ConstantReader annotation,
    BuildStep buildStep,
  ) async {
    if (element is! ClassElement) {
      throw InvalidGenerationSourceError(
        CodegenDiagnostic.fromElement(
          element,
          annotation: '@RestClient',
          message: '@RestClient can only be applied to classes.',
        ).toString(),
        element: element,
      );
    }

    final ParsedClient parsed = ClientParser.parseClass(element);
    return emitClient(parsed);
  }
}
