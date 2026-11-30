class SoftApState {
  const SoftApState({required this.channelNumber, required this.frequency,
    this.storedAvailable = true, this.runtimeFrequencies = const []});
  final int? channelNumber;
  final int? frequency;
  final bool storedAvailable;
  final List<int> runtimeFrequencies;
}
class SoftApStateParser {
  static SoftApState? parse(String commandOutput) {
    final runtime = RegExp(r'^Runtime frequencies = (.*)$', multiLine: true)
        .firstMatch(commandOutput);
    final frequencies = (runtime?.group(1) ?? '').split(',')
        .map((s) => int.tryParse(s.trim())).whereType<int>()
        .where((f) => f >= 2412 && f <= 7125).toSet().toList()..sort();
    final match = RegExp(r'Channels = \{([^}]*)\}').firstMatch(commandOutput);
    if (match == null) {
      if (runtime == null) return null;
      return SoftApState(channelNumber: null, frequency: null,
          storedAvailable: false, runtimeFrequencies: frequencies);
    }
    for (final entry in match.group(1)!.split(',')) {
      final parts = entry.split('=');
      if (parts.length != 2) continue;
      final band = int.tryParse(parts[0].trim());
      final channel = int.tryParse(parts[1].trim());
      if (band == null || channel == null || channel == 0) continue;
      final frequency = switch (band) {
        1 => channel == 14 ? 2484 : 2407 + 5 * channel,
        2 => 5000 + 5 * channel,
        _ => null,
      };
      return SoftApState(channelNumber: channel, frequency: frequency,
          runtimeFrequencies: frequencies);
    }
    return SoftApState(channelNumber: null, frequency: null,
        runtimeFrequencies: frequencies);
  }
}
