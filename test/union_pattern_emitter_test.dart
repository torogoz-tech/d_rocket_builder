import 'package:d_rocket_builder/src/serializer/union_pattern_emitter.dart';
import 'package:test/test.dart';

void main() {
  test('emits a typed matcher with one callback per union case', () {
    final String source = emitUnionPatternHelper(
      rootName: 'PaymentMethod',
      rootType: '_m0.PaymentMethod',
      cases: <({String type, String parameter})>[
        (type: '_m1.CardPayment', parameter: 'cardPayment'),
        (type: '_m2.CashPayment', parameter: 'cashPayment'),
      ],
    );

    expect(source, contains('R matchPaymentMethod<R>('));
    expect(
      source,
      contains(
        'required R Function(_m1.CardPayment value) cardPayment,',
      ),
    );
    expect(
      source,
      contains(
        'required R Function(_m2.CashPayment value) cashPayment,',
      ),
    );
    expect(source, contains('_m1.CardPayment value => cardPayment(value),'));
    expect(source, contains('_m2.CashPayment value => cashPayment(value),'));
    expect(source, contains('Unknown PaymentMethod subtype'));
  });

  test('does not emit an empty helper', () {
    expect(
      emitUnionPatternHelper(
        rootName: 'EmptyUnion',
        rootType: '_m0.EmptyUnion',
        cases: <({String type, String parameter})>[],
      ),
      isEmpty,
    );
  });
}
