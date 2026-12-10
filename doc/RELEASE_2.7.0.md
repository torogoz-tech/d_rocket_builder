# d_rocket_builder 2.7.0

- Aligns serializer, REST, ORM, migration, realtime and form generation with
  the d_rocket 2.7.0 runtime.
- Verifies generated fixtures with the pinned analyzer, build and test
  toolchain.
- Keeps generated output compatible when 2.7.0 annotations and options are not
  used.

## Diagnostics

- Adds `CodegenDiagnostic` context for annotated-element failures. The
  formatter includes source path, line, column, annotation and symbol so
  generic, nullability and annotation errors are actionable in build logs.
