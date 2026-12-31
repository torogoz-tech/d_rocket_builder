import 'package:d_rocket_builder/src/rest/emitter.dart';
import 'package:d_rocket_builder/src/rest/parser.dart';
import 'package:test/test.dart';

void main() {
  test('generated REST clients suppress diagnostics for optional cache fields',
      () {
    final String source = emitClient(
      ParsedClient(
        className: 'DiagnosticClient',
        baseUrl: 'https://generated.example',
        classPath: '',
        classHeaders: const <String, String>{},
        classTimeout: null,
        methods: <ParsedMethod>[
          ParsedMethod(
            name: 'load',
            verb: 'GET',
            path: '/items',
            methodHeaders: const <String, String>{},
            returnType: ParsedReturnType(
              dartType: 'dynamic',
              isVoid: false,
              isDynamic: true,
              isList: false,
              isMap: false,
            ),
            parameters: const <ParsedParameter>[],
            timeout: null,
          ),
        ],
      ),
    );

    expect(source, contains('unused_field'));
  });

  test('emits a runtime base URL override for each client instance', () {
    final String source = emitClient(
      ParsedClient(
        className: 'ExampleClient',
        baseUrl: 'https://generated.example',
        classPath: '',
        classHeaders: const <String, String>{},
        classTimeout: null,
        methods: <ParsedMethod>[
          ParsedMethod(
            name: 'load',
            verb: 'GET',
            path: '/items',
            methodHeaders: const <String, String>{},
            returnType: ParsedReturnType(
              dartType: 'PaginationResponse?',
              isVoid: false,
              isDynamic: false,
              isList: false,
              isMap: false,
            ),
            parameters: const <ParsedParameter>[],
            timeout: null,
          ),
        ],
      ),
    );

    expect(source, contains('config?.baseUrl ??'));
    expect(source, contains('baseUrl: _baseUrl'));
    expect(source, contains('dRest.decodeBody<PaginationResponse>(data)'));
    expect(source, isNot(contains("baseUrl: 'https://generated.example'")));
  });

  test('serializes enum query, path and header parameters by name', () {
    final String source = emitClient(
      ParsedClient(
        className: 'LocationClient',
        baseUrl: 'https://generated.example',
        classPath: '',
        classHeaders: const <String, String>{},
        classTimeout: null,
        methods: <ParsedMethod>[
          ParsedMethod(
            name: 'find',
            verb: 'GET',
            path: '/locations/{status}',
            methodHeaders: const <String, String>{},
            returnType: ParsedReturnType(
              dartType: 'dynamic',
              isVoid: false,
              isDynamic: true,
              isList: false,
              isMap: false,
            ),
            parameters: <ParsedParameter>[
              ParsedParameter(
                name: 'status',
                annotationName: 'status',
                kind: ParamKind.path,
                dartType: 'LocationStatus',
                isRequired: true,
                isNullable: false,
                isNamed: false,
                isEnum: true,
              ),
              ParsedParameter(
                name: 'filter',
                annotationName: 'filter',
                kind: ParamKind.query,
                dartType: 'LocationStatus',
                isRequired: true,
                isNullable: false,
                isNamed: false,
                isEnum: true,
              ),
              ParsedParameter(
                name: 'headerStatus',
                annotationName: 'X-Location-Status',
                kind: ParamKind.header,
                dartType: 'LocationStatus',
                isRequired: true,
                isNullable: false,
                isNamed: false,
                isEnum: true,
              ),
            ],
            timeout: null,
          ),
        ],
      ),
    );

    expect(source, contains("'X-Location-Status': '\${headerStatus.name}'"));
    expect(source, contains("'filter': filter.name"));
    expect(source, contains("'status': status.name"));
  });

  test('emits reactive query cache and successful mutation invalidation', () {
    final String source = emitClient(
      ParsedClient(
        className: 'BankingClient',
        baseUrl: 'https://generated.example',
        classPath: '',
        classHeaders: const <String, String>{},
        classTimeout: null,
        methods: <ParsedMethod>[
          ParsedMethod(
            name: 'watchAccount',
            verb: 'GET',
            path: '/accounts/{id}',
            methodHeaders: const <String, String>{},
            returnType: ParsedReturnType(
              dartType: 'Stream<Account>',
              isVoid: false,
              isDynamic: false,
              isList: false,
              isMap: false,
              isStream: true,
              innerType: 'Account',
            ),
            parameters: <ParsedParameter>[
              ParsedParameter(
                name: 'id',
                annotationName: 'id',
                kind: ParamKind.path,
                dartType: 'String',
                isRequired: true,
                isNullable: false,
                isNamed: false,
              ),
            ],
            timeout: null,
            queryCacheTags: const <String>['account:{id}'],
            queryCacheStaleTime: const Duration(seconds: 30),
            queryCacheTime: const Duration(minutes: 5),
          ),
          ParsedMethod(
            name: 'transfer',
            verb: 'POST',
            path: '/transfers',
            methodHeaders: const <String, String>{},
            returnType: ParsedReturnType(
              dartType: 'TransferReceipt',
              isVoid: false,
              isDynamic: false,
              isList: false,
              isMap: false,
            ),
            parameters: <ParsedParameter>[
              ParsedParameter(
                name: 'request',
                annotationName: null,
                kind: ParamKind.body,
                dartType: 'TransferRequest',
                isRequired: true,
                isNullable: false,
                isNamed: false,
              ),
            ],
            timeout: null,
            invalidationTags: const <String>['account:{request.sourceId}'],
          ),
        ],
      ),
    );

    expect(source, contains('Stream<Account> watchAccount'));
    expect(source, contains('_queryCache.watch<Account>'));
    expect(source, contains("'account:{id}'"));
    expect(source, contains('_queryCache.invalidate'));
    expect(source, contains("'request.sourceId': request.sourceId"));
  });

  test('emits typed RestPage item decoding', () {
    final String source = emitClient(
      ParsedClient(
        className: 'PageClient',
        baseUrl: 'https://generated.example',
        classPath: '',
        classHeaders: const <String, String>{},
        classTimeout: null,
        methods: <ParsedMethod>[
          ParsedMethod(
            name: 'list',
            verb: 'GET',
            path: '/items',
            methodHeaders: const <String, String>{},
            returnType: ParsedReturnType(
              dartType: 'RestPage<Item>',
              isVoid: false,
              isDynamic: false,
              isList: false,
              isMap: false,
              innerType: 'Item',
              isPage: true,
            ),
            parameters: const <ParsedParameter>[],
            timeout: null,
          ),
        ],
      ),
    );

    expect(source, contains('invokePageRequest<Item>'));
    expect(source, contains('RestPage<Item>.fromResponse'));
    expect(source, contains('dRest.decodeBody<Item>(item)'));
  });

  test('propagates an annotated CancelToken without serializing it', () {
    final String source = emitClient(
      ParsedClient(
        className: 'TransferClient',
        baseUrl: 'https://generated.example',
        classPath: '',
        classHeaders: const <String, String>{},
        classTimeout: null,
        methods: <ParsedMethod>[
          ParsedMethod(
            name: 'download',
            verb: 'GET',
            path: '/file',
            methodHeaders: const <String, String>{},
            returnType: ParsedReturnType(
              dartType: 'List<int>',
              isVoid: false,
              isDynamic: false,
              isList: true,
              isMap: false,
              innerType: 'int',
            ),
            parameters: <ParsedParameter>[
              ParsedParameter(
                name: 'cancelToken',
                annotationName: null,
                kind: ParamKind.cancel,
                dartType: 'CancelToken?',
                isRequired: false,
                isNullable: true,
                isNamed: true,
              ),
            ],
            timeout: null,
          ),
        ],
      ),
    );

    expect(source, contains('cancelToken: cancelToken'));
    expect(source, isNot(contains('queryParameters')));
    expect(source, isNot(contains("'cancelToken'")));
  });

  test('propagates an annotated transfer progress callback', () {
    final String source = emitClient(
      ParsedClient(
        className: 'ProgressClient',
        baseUrl: 'https://generated.example',
        classPath: '',
        classHeaders: const <String, String>{},
        classTimeout: null,
        methods: <ParsedMethod>[
          ParsedMethod(
            name: 'load',
            verb: 'GET',
            path: '/file',
            methodHeaders: const <String, String>{},
            returnType: ParsedReturnType(
              dartType: 'List<int>',
              isVoid: false,
              isDynamic: false,
              isList: true,
              isMap: false,
              innerType: 'int',
            ),
            parameters: <ParsedParameter>[
              ParsedParameter(
                name: 'onProgress',
                annotationName: null,
                kind: ParamKind.progress,
                dartType: 'RestTransferProgressCallback?',
                isRequired: false,
                isNullable: true,
                isNamed: true,
              ),
            ],
            timeout: null,
          ),
        ],
      ),
    );

    expect(source, contains('onProgress: onProgress'));
    expect(source, isNot(contains("'onProgress'")));
  });

  test('uses response-aware page decoding when invalidating a mutation', () {
    final String source = emitClient(
      ParsedClient(
        className: 'PageMutationClient',
        baseUrl: 'https://generated.example',
        classPath: '',
        classHeaders: const <String, String>{},
        classTimeout: null,
        methods: <ParsedMethod>[
          ParsedMethod(
            name: 'refreshItems',
            verb: 'POST',
            path: '/items/refresh',
            methodHeaders: const <String, String>{},
            returnType: ParsedReturnType(
              dartType: 'RestPage<Item>',
              isVoid: false,
              isDynamic: false,
              isList: false,
              isMap: false,
              innerType: 'Item',
              isPage: true,
            ),
            parameters: const <ParsedParameter>[],
            timeout: null,
            invalidationTags: const <String>['items'],
          ),
        ],
      ),
    );

    expect(source, contains('final RestPage<Item> _result ='));
    expect(source, contains('await invokePageRequest<Item>'));
    expect(source, contains('RestPage<Item>.fromResponse'));
    expect(source, contains('_queryCache.invalidate'));
  });

  test('emits multipart body for Part parameters', () {
    final String source = emitClient(
      ParsedClient(
        className: 'UploadClient',
        baseUrl: 'https://generated.example',
        classPath: '',
        classHeaders: const <String, String>{},
        classTimeout: null,
        methods: <ParsedMethod>[
          ParsedMethod(
            name: 'upload',
            verb: 'POST',
            path: '/files',
            methodHeaders: const <String, String>{},
            returnType: ParsedReturnType(
              dartType: 'dynamic',
              isVoid: false,
              isDynamic: true,
              isList: false,
              isMap: false,
            ),
            parameters: <ParsedParameter>[
              ParsedParameter(
                name: 'file',
                annotationName: 'file',
                kind: ParamKind.part,
                dartType: 'List<int>',
                isRequired: true,
                isNullable: false,
                isNamed: false,
              ),
            ],
            timeout: null,
          ),
        ],
      ),
    );

    expect(source, contains('RestMultipartBody _multipart'));
    expect(source, contains('RestMultipartPart.fromValue'));
    expect(
        source, contains("_headers['Content-Type'] = _multipart.contentType"));
    expect(source, contains('body: _multipart.toBytes()'));
  });
}
