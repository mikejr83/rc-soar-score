import 'package:soar_score_core/soar_score_core.dart';
import 'package:test/test.dart';

void main() {
  group('ClientVersion.tryParse', () {
    test('reads major.minor.patch and ignores a suffix or a leading v', () {
      expect(ClientVersion.tryParse('0.2.0').toString(), '0.2.0');
      expect(ClientVersion.tryParse('v1.12.3').toString(), '1.12.3');
      expect(ClientVersion.tryParse('0.1.0-alpha.7').toString(), '0.1.0');
      expect(ClientVersion.tryParse('0.1.0+4').toString(), '0.1.0');
    });

    test('returns null for anything else', () {
      for (final text in [null, '', '1.2', 'banana', '1.2.x', '1.2.3.4']) {
        expect(ClientVersion.tryParse(text), isNull, reason: '$text');
      }
    });
  });

  test('versions compare numerically, not as text', () {
    final low = ClientVersion.tryParse('0.9.0')!;
    final high = ClientVersion.tryParse('0.10.0')!;

    expect(low < high, isTrue);
    expect(high < low, isFalse);
    expect(low == ClientVersion.tryParse('0.9.0-beta.1'), isTrue);
  });
}
