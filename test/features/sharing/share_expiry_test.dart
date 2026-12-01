import 'package:ctrlgo/features/sharing/domain/share.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final morning = DateTime(2026, 12, 1, 9, 41);

  test('fixed durations count from now', () {
    expect(
      expiresAtFor(ShareDuration.minutes15, morning),
      DateTime(2026, 12, 1, 9, 56),
    );
    expect(
      expiresAtFor(ShareDuration.hour1, morning),
      DateTime(2026, 12, 1, 10, 41),
    );
  });

  test('Today ends at 6 PM, or midnight from 5 PM', () {
    expect(
      expiresAtFor(ShareDuration.today, morning),
      DateTime(2026, 12, 1, 18),
    );
    expect(
      expiresAtFor(ShareDuration.today, DateTime(2026, 12, 1, 16, 59)),
      DateTime(2026, 12, 1, 18),
    );
    expect(
      expiresAtFor(ShareDuration.today, DateTime(2026, 12, 1, 17)),
      DateTime(2026, 12, 2),
    );
    // Across a month end.
    expect(
      expiresAtFor(ShareDuration.today, DateTime(2026, 12, 31, 20)),
      DateTime(2027),
    );
  });

  test('Always still ends: 24 hours, renewable', () {
    expect(
      expiresAtFor(ShareDuration.always, morning),
      DateTime(2026, 12, 2, 9, 41),
    );
  });

  test('a share is active until, not at, its expiry', () {
    final share = Share(
      ownerId: 'aisyah',
      audienceIds: const ['weijie'],
      mode: ShareMode.live,
      startsAt: morning,
      expiresAt: expiresAtFor(ShareDuration.minutes15, morning),
    );
    expect(share.isActiveAt(morning), isTrue);
    expect(share.isActiveAt(DateTime(2026, 12, 1, 9, 55, 59)), isTrue);
    expect(share.isActiveAt(DateTime(2026, 12, 1, 9, 56)), isFalse);
  });
}
