import {
  assertFails,
  assertSucceeds,
  type RulesTestEnvironment,
} from '@firebase/rules-unit-testing';
import { deleteApp, initializeApp, type App } from 'firebase-admin/app';
import { getFirestore, Timestamp } from 'firebase-admin/firestore';
import {
  deleteDoc,
  doc,
  getDoc,
  serverTimestamp,
  setDoc,
  Timestamp as ClientTimestamp,
  updateDoc,
} from 'firebase/firestore';
import { afterAll, beforeAll, beforeEach, describe, expect, it } from 'vitest';
import { deleteExpiredShares } from '../src/shares';
import { rulesEnv } from './rules_env';

const minutes = (n: number) => new Date(Date.now() + n * 60_000);

describe('shares (3.4)', () => {
  let env: RulesTestEnvironment;
  let admin: App;
  const as = (uid: string) => env.authenticatedContext(uid).firestore();

  /** What the app writes when Aisyah shares with Wei Jie. */
  const share = (expires: Date, extra: Record<string, unknown> = {}) =>
    setDoc(doc(as('aisyah'), 'shares/aisyah'), {
      ownerId: 'aisyah',
      audienceIds: ['weijie'],
      mode: 'live',
      startsAt: serverTimestamp(),
      expiresAt: ClientTimestamp.fromDate(expires),
      untilStopped: false,
      ...extra,
    });

  /** A share written past the rules, e.g. one that has already ended. */
  const seed = (owner: string, expires: Date) =>
    getFirestore(admin)
      .doc(`shares/${owner}`)
      .set({
        ownerId: owner,
        audienceIds: ['weijie'],
        mode: 'live',
        startsAt: Timestamp.now(),
        expiresAt: Timestamp.fromDate(expires),
        untilStopped: false,
      });

  beforeAll(async () => {
    env = await rulesEnv();
    admin = initializeApp({ projectId: 'demo-ctrlgo' }, 'shares-test');
  });
  afterAll(async () => {
    await env.cleanup();
    await deleteApp(admin);
  });
  beforeEach(() => env.clearFirestore());

  describe('starting', () => {
    it('you can share with friends for up to 24 hours', async () => {
      await assertSucceeds(share(minutes(24 * 60)));
    });

    it('sharing again replaces your share', async () => {
      await share(minutes(15));
      await assertSucceeds(share(minutes(60), { audienceIds: ['hafiz'] }));
    });

    it('but cannot backdate its start', async () => {
      await share(minutes(15));
      await assertFails(
        share(minutes(60), { startsAt: ClientTimestamp.fromDate(minutes(-90)) }),
      );
    });

    it('not without an end, or past 24 hours', async () => {
      await assertFails(share(minutes(25 * 60)));
      await assertFails(
        setDoc(doc(as('aisyah'), 'shares/aisyah'), {
          ownerId: 'aisyah',
          audienceIds: ['weijie'],
          mode: 'live',
          startsAt: serverTimestamp(),
          untilStopped: true,
        }),
      );
    });

    it('not already ended', async () => {
      await assertFails(share(minutes(-1)));
    });

    it('not with nobody, or with yourself', async () => {
      await assertFails(share(minutes(60), { audienceIds: [] }));
      await assertFails(share(minutes(60), { audienceIds: ['aisyah'] }));
    });

    it('a trip share carries its destination and ETA', async () => {
      await assertSucceeds(
        share(minutes(90), {
          mode: 'eta',
          destination: 'Suria KLCC',
          eta: ClientTimestamp.fromDate(minutes(30)),
          endsOnArrival: true,
        }),
      );
      await assertSucceeds(
        updateDoc(doc(as('aisyah'), 'shares/aisyah'), {
          eta: ClientTimestamp.fromDate(minutes(25)),
        }),
      );
      await assertFails(
        updateDoc(doc(as('weijie'), 'shares/aisyah'), {
          eta: ClientTimestamp.fromDate(minutes(5)),
        }),
      );
      await assertFails(share(minutes(90), { eta: 'soon' }));
      await assertFails(share(minutes(90), { destination: 'x'.repeat(121) }));
    });

    it('not an unknown mode or extra fields', async () => {
      await assertFails(share(minutes(60), { mode: 'history' }));
      await assertFails(share(minutes(60), { lat: 3.1 }));
    });

    it("not someone else's location", async () => {
      await assertFails(
        setDoc(doc(as('weijie'), 'shares/aisyah'), {
          ownerId: 'aisyah',
          audienceIds: ['weijie'],
          mode: 'live',
          startsAt: serverTimestamp(),
          expiresAt: ClientTimestamp.fromDate(minutes(60)),
          untilStopped: false,
        }),
      );
    });
  });

  describe('reading and changing', () => {
    beforeEach(() => share(minutes(60)));

    it('the owner and the audience can read it; others cannot', async () => {
      await assertSucceeds(getDoc(doc(as('aisyah'), 'shares/aisyah')));
      await assertSucceeds(getDoc(doc(as('weijie'), 'shares/aisyah')));
      await assertFails(getDoc(doc(as('hafiz'), 'shares/aisyah')));
    });

    it('someone the owner blocked cannot read it', async () => {
      await env.withSecurityRulesDisabled((ctx) =>
        setDoc(doc(ctx.firestore(), 'blocks/aisyah_weijie'), {
          blockerId: 'aisyah',
          blockedId: 'weijie',
        }),
      );
      await assertFails(getDoc(doc(as('weijie'), 'shares/aisyah')));
    });

    it('the owner can extend it within 24 hours, not beyond', async () => {
      const ref = doc(as('aisyah'), 'shares/aisyah');
      await assertSucceeds(
        updateDoc(ref, { expiresAt: ClientTimestamp.fromDate(minutes(600)) }),
      );
      await assertFails(
        updateDoc(ref, {
          expiresAt: ClientTimestamp.fromDate(minutes(48 * 60)),
        }),
      );
    });

    it('the audience cannot change or stop it; the owner can stop it', async () => {
      const theirs = doc(as('weijie'), 'shares/aisyah');
      await assertFails(updateDoc(theirs, { audienceIds: ['weijie', 'hafiz'] }));
      await assertFails(deleteDoc(theirs));
      await assertSucceeds(deleteDoc(doc(as('aisyah'), 'shares/aisyah')));
    });
  });

  describe('expiry', () => {
    it('an ended share is hidden from its audience at once', async () => {
      await seed('aisyah', minutes(-1));
      await assertFails(getDoc(doc(as('weijie'), 'shares/aisyah')));
    });

    it('the function deletes ended shares and keeps live ones', async () => {
      await seed('aisyah', minutes(-1));
      await seed('hafiz', minutes(30));

      const deleted = await deleteExpiredShares(getFirestore(admin), new Date());

      expect(deleted).toBe(1);
      const db = getFirestore(admin);
      expect((await db.doc('shares/aisyah').get()).exists).toBe(false);
      expect((await db.doc('shares/hafiz').get()).exists).toBe(true);
      // The audience still sees the live one, and nothing of the ended one.
      await assertSucceeds(getDoc(doc(as('weijie'), 'shares/hafiz')));
      const gone = await getDoc(doc(as('aisyah'), 'shares/aisyah'));
      expect(gone.exists()).toBe(false);
    });
  });
});
