# d_rocket_builder 3.0.1

This maintenance release hardens the runtime contract and adds regression coverage for reported ORM, migration, sync, realtime, form, serialization and security cases.

The 3.0.0 builder generates versioned transport manifests for REST, SSE,
WebSocket and Sync annotations, deterministic contract fingerprints and
compatibility reports. It also emits the existing serializer, REST, ORM,
realtime and form outputs without requiring manual edits to generated files.

The builder remains a `build_runner` integration. Run generation from a clean
consumer and validate the generated Dart with `dart analyze` and the package
compatibility fixture as part of release validation.

Contract tooling also includes `JsonSchemaImporter` and `JsonSchemaValidator`.
The importer normalizes external object schemas while the validator checks
payloads with stable paths for required fields, nullability, enums, UUIDs,
date-times, decimals, arrays and `$ref` models. Imported schemas remain review
input; annotated d_rocket models remain the source of truth for generated code.

Invalid annotations and unsupported generated-contract shapes report the
originating file, symbol, annotation and source position. This diagnostic
format is shared by REST, ORM, serialization, forms and realtime generation,
so build failures can be fixed at the declaration instead of by inspecting a
generated file.
