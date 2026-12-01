import 'package:ctrlgo/features/friends/domain/friends.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('pairId is the same either way round', () {
    expect(pairId('weijie', 'aisyah'), 'aisyah_weijie');
    expect(pairId('aisyah', 'weijie'), 'aisyah_weijie');
  });

  test('invite links round-trip to the username', () {
    final link = inviteLink('aisyah.r').toString();
    expect(link, 'https://ctrlgo.app/u/aisyah.r');
    expect(usernameFromInvite(link), 'aisyah.r');
  });

  test('anything else is not an invite', () {
    expect(usernameFromInvite('https://evil.example/u/aisyah'), isNull);
    expect(usernameFromInvite('https://ctrlgo.app/g/abc'), isNull);
    expect(usernameFromInvite('https://ctrlgo.app/u/'), isNull);
    expect(usernameFromInvite('hello'), isNull);
  });
}
