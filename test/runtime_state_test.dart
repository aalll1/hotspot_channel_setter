import 'package:flutter_test/flutter_test.dart';
import 'package:wifi_channel_setter/services/soft_ap_state_parser.dart';
void main() {
  test('stored config alone is not live evidence', () {
    final s = SoftApStateParser.parse('Channels = {2=36}')!;
    expect(s.frequency, 5180);
    expect(s.runtimeFrequencies, isEmpty);
  });
  test('live mismatch is preserved', () {
    final s = SoftApStateParser.parse('Channels = {2=36}\nRuntime frequencies = 5745')!;
    expect(s.frequency, 5180);
    expect(s.runtimeFrequencies, [5745]);
  });
  test('unknown stored state is not auto', () {
    final s = SoftApStateParser.parse('Stored configuration unavailable\nRuntime frequencies = 5180')!;
    expect(s.storedAvailable, isFalse);
    expect(s.runtimeFrequencies, [5180]);
  });
}
