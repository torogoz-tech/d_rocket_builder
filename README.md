# d_rocket_builder

> **Codegen for the [d_rocket 3.0](https://pub.dev/packages/d_rocket) release line.**

<p align="center">
  <img src="assets/banner.png" alt="d_rocket_builder banner" width="100%">
</p>

This is the **build-time** companion to `d_rocket`. It runs under
`build_runner` and emits all the wiring you don't want to write by
hand: serializers, REST clients, ORM metadata, migrations, model-driven forms, and
the central `initializeD()` registry call.

Generated REST methods can accept a cancellation token directly:

```dart
@HttpGet('/reports/{id}')
Future<Report> getReport(
  @Path('id') String id,
  @Cancel() CancelToken? cancelToken,
);
```

The token is transport metadata and is not sent as request data.

Transfer progress can be declared the same way:

```dart
@HttpGet('/file')
Future<List<int>> download(
  @Progress() RestTransferProgressCallback? onProgress,
);
```

## Builders

| Builder | What it emits |
|---|---|
| `d_rocket_builder:record` | Per-class `_$NameInit` part and a central `register<Name>Record()` call. |
| `d_rocket_builder:serializer` | Per-class `fromJson` / `toJson` and a `register<Name>Serializer()` call. |
| `d_rocket_builder:rest_client` | Per-interface `_$ClientImpl` plus a `register<Name>RestClient()` factory. |
| `d_rocket_builder:rocket_table` | Per-class `EntityMeta` literal and a `register<Name>EntityMeta()` helper. |
| `d_rocket_builder:record_registry` | A single `lib/d_rocket_registry.g.dart` that wires up everything via `initializeD()`. |
| `d_rocket_builder:rocket_migration` | Per-`@Migration` function, a `_$<Name>` `MigrationBase` class. |
| `d_rocket_builder:realtime` | Per-`@WebSocketClient` / `@SseClient`, a typed `Stream<T>` client. |
| `d_rocket_builder:form` | Per-`@Form` model, a `<ModelName>Form` adapter with typed fields, conversion and validation. |

The codegen is the reason the runtime can offer a single
`initializeD()` call: every annotation in the project is collected
into a central `d_rocket_registry.g.dart` that registers
serializers, REST clients, and ORM metadata at startup.

## Installation

Add the builder as a **dev** dependency (it must NOT be in your
main dependencies — it never ships with the app):

```yaml
dependencies:
  d_rocket: ^3.0.2

dev_dependencies:
  d_rocket_builder: ^3.0.2
  build_runner: ^2.4.13
```

Then fetch and run the generator:

```bash
dart pub get
dart run build_runner build --delete-conflicting-outputs
```

The first run creates `d_rocket_registry.g.dart` and a
`*.d_rocket_*.g.dart` file next to every annotated source file.
Re-run the generator after every schema or API change.

## Quickstart

A minimal `pubspec.yaml` snippet for a project that uses
serialization, REST, and the ORM:

```yaml
name: my_app
description: My first d_rocket app
publish_to: none

environment:
  sdk: ^3.11.5
  flutter: ">=3.10.0"

dependencies:
  d_rocket: ^3.0.2
  d_rocket_engine_sqlite: ^3.0.2

dev_dependencies:
  d_rocket_builder: ^3.0.2
  build_runner: ^2.4.13
```

Annotate your models:

```dart
@Serializable()
class Customer {
  Customer({required this.id, required this.name, required this.email});
  final int id;
  final String name;
  final String email;
}

@RestClient(baseUrl: 'https://api.example.com')
abstract class ShopClient {
  @HttpGet('/customers/{id}')
  Future<Customer> getCustomer(@Path('id') int id);
}

@Table()
class CustomerEntity {
  @PrimaryKey(autoIncrement: true) late int id;
  @Column() late String name;
  @Column() late String email;
}
```

Run the generator:

```bash
dart run build_runner build
```

A new file `lib/d_rocket_registry.g.dart` now contains your
`initializeD()` function. Call it in `main()`:

```dart
import 'package:my_app/d_rocket_registry.g.dart';

void main() {
  initializeD();
  // every @Serializable, @RestClient, and @Table
  // in the project is now wired up.
  runApp(const MyApp());
}
```

When a generated REST or realtime contract returns a concrete generic model,
the registry also emits its serializer registration. For example,
`ResponseModel<VehicleResponse>` and
`ResponseModel<List<VehicleResponse>>` are discovered from the client methods,
including the nested list decoder. No manual registration is needed for those
contract shapes; unconstrained generic classes are still left for explicit
application registration.

The generated registry qualifies imported types correctly. This is important
when the generic response class and its concrete model are declared in
different libraries; the emitted Dart uses the registry import aliases and
compiles without manual edits.

## Generated value helpers

Use `deepCopy: true` with `@Serializable` when a model should expose a typed
`deepCopy()` helper in addition to the existing opt-in `copyWith` and equality
helpers. The generated copy recursively clones lists, sets, maps and nested
models that are registered with `@Serializable`:

```dart
@Serializable(copyWith: true, equality: true, deepCopy: true)
class Account {
  const Account({required this.id, required this.tags});

  final String id;
  final List<String> tags;
}
```

Scalar values remain unchanged, and the feature is opt-in so existing generated
models keep their current API.

## What gets generated

For a class `Foo` annotated with `@Serializable()`:

- `Foo.fromJson(Map<String, Object?> json)` — named factory.
- `Map<String, Object?> toJson()` on `Foo`.
- `registerFooSerializer()` call in `d_rocket_registry.g.dart`.

For an interface `IBar` annotated with `@RestClient`:

- `_$BarClient implements IBar` (private to the generated file).
- Per-method implementation that builds the HTTP request,
  runs the interceptor chain, applies retry / rate-limit /
  circuit-breaker, decodes the response, and deserializes
  through the registered serializer.
- `registerBarRestClient()` factory.

For a class `Baz` annotated with `@Table`:

- `_$TableBaz.entityMeta` — the `EntityMeta` literal consumed
  by the engine's `QueryProvider`.
- `registerBazEntityMeta()` helper.

For a class `Qux` annotated with `@WebSocketClient` /
`@SseClient`:

- A typed `Stream<Qux>` client implementation.

For a model `LoginRequest` annotated with `@Form`:

- `LoginRequestForm` in `*.d_rocket_form.g.dart`.
- Typed field states with `value`, `error`, `errors`, `errorCode`,
  `bind()`, `bindRaw()`, `validate()` and `build()`.
- Generated raw parsers for numeric, boolean, date and enum inputs.
- Independent output from serializer, REST, ORM and realtime builders.

The complete Forms contract is documented in
[`doc/RELEASE_2.2.0.md`](https://github.com/torogoz-tech/d_rocket_builder/blob/main/doc/RELEASE_2.2.0.md). The observable field and
`d_rocket_flutter` controller binding additions are documented in the
[`d_rocket_builder 3.0.0 release guide`](https://github.com/torogoz-tech/d_rocket_builder/blob/main/doc/RELEASE_3.0.0.md).

The 3.0 platform contracts are documented in the core package's
[platform-contract guide](https://github.com/torogoz-tech/d_rocket/blob/main/doc/3.0-platform-contracts.md)
and the [migration guide](https://github.com/torogoz-tech/d_rocket/blob/main/doc/11-migration-2-x-to-3-0.md).
They cover generated contracts, state adapters, identity lifecycle and
published-consumer validation.

The central registry emits `getDrocketTransportContracts()` and the
`dRocketTransportContracts` list. These versioned REST, SSE, WebSocket and
Sync manifests are derived from existing annotations and can be consumed by
release gates, diagnostics and documentation tooling.

## Contract compatibility

The builder package exports `ContractFingerprint` and
`ContractCompatibilityChecker` for CI release gates. Feed them a generated
JSON/OpenAPI contract map to detect removed fields, nullability/type changes,
enum changes and endpoint changes without maintaining a second model language.
The result is machine-readable through `ContractCompatibilityReport.toJson()`.

The builder also exposes `JsonSchemaImporter` for consuming object definitions
from JSON Schema 2020-12 documents. It accepts OpenAPI-style
`components.schemas`, a top-level `schemas` map, or one titled root object and
normalizes required fields, nullability, formats, enums, arrays and `$ref`
metadata:

```dart
final definitions = const JsonSchemaImporter().definitions(document);
final account = definitions.singleWhere((item) => item.name == 'Account');
final id = account.properties['id'];
print(id?.format); // uuid
```

The importer is an interoperability boundary only. d_rocket annotations remain
the source of truth for generated code; imported metadata must be reviewed and
mapped into the application's annotated contracts before generation.

For payload checks in contract tests and release gates, use
`JsonSchemaValidator`. It validates required properties, unknown properties
when `additionalProperties` is disabled, nested `$ref` values, nullable
`anyOf`, arrays, enums, UUIDs, RFC 3339 date-times and decimal numbers or
decimal strings. Failures retain stable JSON paths and machine-readable codes:

```dart
const validator = JsonSchemaValidator(openApiDocument);
final result = validator.validate(payload, schemaName: 'Account');
if (!result.isValid) {
  for (final error in result.errors) {
    print('${error.path}: ${error.code}');
  }
}
```

This validator is intended for contract verification and diagnostics. It does
not replace generated model deserialization or change the runtime serializer's
unknown-key policy.

The same check is available to CI and support scripts:

```bash
dart run tool/validate_json_schema_payload.dart \
  openapi.json Account payload.json
```

The command prints `{ "valid": ..., "errors": [...] }` and returns exit code
`1` when the payload does not satisfy the selected schema, or `64` when its
arguments are invalid.

For adoption guidance and complete REST, SQLite, forms and realtime examples,
see the core framework's [use-case guide](https://github.com/torogoz-tech/d_rocket/blob/main/doc/15-use-cases.md).

## Lint rules

The lints moved to the dedicated
[`d_rocket_lints`](https://pub.dev/packages/d_rocket_lints)
package. `d_rocket_builder` re-exports them for convenience,
but new code should depend on `d_rocket_lints` directly:

- `d_rocket_untranslated_closure_linq` — flags LINQ operators
  used on raw `Iterable<T>` without an `Expr` (these evaluate
  in-memory only and can't be pushed to SQL).
- `d_rocket_n_plus_one` — flags LINQ queries that trigger
  N+1 round-trips. Promotes `include_<T>()` and pre-fetch.

Enable them in your `analysis_options.yaml`:

```yaml
plugins:
  d_rocket_lints: ^3.0.0
```

## CLI tools

The CLIs ship in the [`d_rocket`](https://pub.dev/packages/d_rocket)
runtime package, not here. The two executables are:

```bash
# Scaffold a new migration with the right id, class name,
# and pre-filled up() / down() bodies.
dart run d_rocket:migration add create_inventory_table
# ✓ Created lib/db/migrations/M005_create_inventory_table.dart

# Validate that the migration history is contiguous (no gaps).
dart run d_rocket:migration doctor
# ✓ Migration history is contiguous (5 migrations).
```

The `migration add` command supports a codegen path that
pre-fills the `up()` / `down()` body from the schema diff
between the codegen-emitted `EntityMeta[]` and the live DB
schema. See `d_rocket:migration add --help` for details.

## Support

- Source: <https://github.com/torogoz-tech/d_rocket_builder>
- Issues: <https://github.com/torogoz-tech/d_rocket_builder/issues>

## License

MIT — see [LICENSE](https://github.com/torogoz-tech/d_rocket_builder/blob/main/LICENSE). Copyright (c) 2026 Torogoz Tech.

## Author

**Abner Velasco** — *Arquitecto de Soluciones*

[![LinkedIn](https://img.shields.io/badge/LinkedIn-Abner%20Velasco-0A66C2?style=for-the-badge&logo=linkedin&logoColor=white)](https://www.linkedin.com/in/abnervelasco/)
