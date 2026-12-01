import 'package:ctrlgo/features/auth/domain/username.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('normalizes to trimmed lowercase', () {
    expect(normalizeUsername('  Aisyah.R '), 'aisyah.r');
  });

  test('matches validUsername in firestore.rules', () {
    expect(checkUsername('aisyah.r'), isNull);
    expect(checkUsername('wei_jie99'), isNull);
    expect(checkUsername('ai'), UsernameProblem.tooShort);
    expect(checkUsername('a' * 21), UsernameProblem.tooLong);
    expect(checkUsername('ai syah'), UsernameProblem.badCharacters);
    expect(checkUsername('ai-syah'), UsernameProblem.badCharacters);
  });
}
