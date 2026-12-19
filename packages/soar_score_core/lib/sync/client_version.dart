/// An app release number such as `0.2.0` or `0.1.0-alpha.7`, compared by its
/// `major.minor.patch` part only.
///
/// The service uses it to decide whether a native client is too old to talk
/// to it (`min_client_version`), and the client to compare itself against
/// what the service reports.
final class ClientVersion implements Comparable<ClientVersion> {
  const ClientVersion(this.major, this.minor, this.patch);

  /// The request header a native app sends with its release number.
  static const headerName = 'x-client-version';

  /// Parses [text]. A pre-release or build suffix (`-alpha.7`, `+3`) is
  /// ignored, so `0.1.0-alpha.7` is `0.1.0`. Returns null when [text] does
  /// not start with three dot-separated numbers.
  static ClientVersion? tryParse(String? text) {
    if (text == null) return null;
    final match = _pattern.firstMatch(text.trim());
    if (match == null) return null;
    return ClientVersion(
      int.parse(match.group(1)!),
      int.parse(match.group(2)!),
      int.parse(match.group(3)!),
    );
  }

  static final _pattern = RegExp(
    r'^v?(\d{1,9})\.(\d{1,9})\.(\d{1,9})(?:[-+].*)?$',
  );

  final int major;
  final int minor;
  final int patch;

  @override
  int compareTo(ClientVersion other) {
    if (major != other.major) return major.compareTo(other.major);
    if (minor != other.minor) return minor.compareTo(other.minor);
    return patch.compareTo(other.patch);
  }

  bool operator <(ClientVersion other) => compareTo(other) < 0;

  @override
  bool operator ==(Object other) =>
      other is ClientVersion && compareTo(other) == 0;

  @override
  int get hashCode => Object.hash(major, minor, patch);

  @override
  String toString() => '$major.$minor.$patch';
}
