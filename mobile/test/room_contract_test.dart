import 'package:flutter_test/flutter_test.dart';
import 'package:shared_living/contracts/room_api.dart';
import 'package:shared_living/core/formatting/inr.dart';

void main() {
  test('formats integer paise using Indian grouping', () {
    expect(formatInrPaise(1790000), '₹17,900');
    expect(formatInrPaise(6790000), '₹67,900');
    expect(formatInrPaise(null), isNull);
  });

  test('keeps unknown cost amounts nullable', () {
    const payload = CostItemPayload(key: 'refundable_deposit', amountPaise: null);
    expect(formatInrPaise(payload.amountPaise), isNull);
  });
}
