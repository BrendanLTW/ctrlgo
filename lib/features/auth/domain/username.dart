/// Why a username can't be used, before asking the server (PRD §7).
enum UsernameProblem { tooShort, tooLong, badCharacters, taken }

/// Usernames are stored lowercase (PRD §7), so "Aisyah.R" and "aisyah.r"
/// are the same name.
String normalizeUsername(String input) => input.trim().toLowerCase();

final _allowed = RegExp(r'^[a-z0-9._]+$');

/// The first problem with [username] (already normalized), or null if the
/// server can be asked. Mirrors `validUsername` in firestore.rules.
UsernameProblem? checkUsername(String username) {
  if (username.length < 3) return UsernameProblem.tooShort;
  if (username.length > 20) return UsernameProblem.tooLong;
  if (!_allowed.hasMatch(username)) return UsernameProblem.badCharacters;
  return null;
}
