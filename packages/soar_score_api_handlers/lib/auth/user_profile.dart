/// The details of a signed-in person that the identity provider holds.
class UserProfile {
  const UserProfile({
    this.givenName,
    this.familyName,
    this.name,
    this.email,
    this.emailVerified = false,
  });

  /// The identity provider's `given_name`.
  final String? givenName;

  /// The identity provider's `family_name`.
  final String? familyName;

  /// The full display name, used when the given and family names are missing.
  final String? name;

  /// The account's email, when the provider reports one.
  final String? email;

  /// Whether the provider has verified the email.
  final bool emailVerified;
}

/// Thrown by a [UserProfileSource] when the provider cannot be reached or
/// refuses the token.
class UserProfileUnavailableException implements Exception {
  const UserProfileUnavailableException(this.reason);

  /// Why the profile could not be fetched.
  final String reason;

  @override
  String toString() => 'UserProfileUnavailableException: $reason';
}

/// Fetches the profile behind an access token.
///
/// Access tokens carry no name or email, so the first sign-in asks the
/// identity provider once, to fill in the new account.
abstract interface class UserProfileSource {
  /// The profile behind the access token, or throws when it cannot be read.
  Future<UserProfile> fetch(String accessToken);
}
