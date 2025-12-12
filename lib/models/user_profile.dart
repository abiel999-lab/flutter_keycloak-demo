class UserProfile {
  final String username;
  final String email;
  final List<String> groups;
  final List<String> clientRoles;
  final List<String> realmRoles;
  final String primaryGroupExpected;
  final String rawIdToken;

  UserProfile({
    required this.username,
    required this.email,
    required this.groups,
    required this.clientRoles,
    required this.realmRoles,
    required this.primaryGroupExpected,
    required this.rawIdToken,
  });
}
