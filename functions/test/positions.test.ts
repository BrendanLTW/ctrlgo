import {
  assertFails,
  assertSucceeds,
  type RulesTestEnvironment,
} from '@firebase/rules-unit-testing';
import { deleteApp, initializeApp, type App } from 'firebase-admin/app';
import { getFirestore, Timestamp } from 'firebase-admin/firestore';
import {
  collection,
  deleteDoc,
  doc,
  getDoc,
  getDocs,
  query,
  serverTimestamp,
  setDoc,
  Timestamp as ClientTimestamp,
  updateDoc,
  where,
  writeBatch,
} from 'firebase/firestore';
import { afterAll, beforeAll, beforeEach, describe, expect, it } from 'vitest';
import { deleteExpiredShares } from '../src/shares';
import { rulesEnv } from './rules_env';

const minutes = (n: number) => new Date(Date.now() + n * 60_000);

describe('live positions (3.5)', () => {
  let env: RulesTestEnvironment;
  let admin: App;
  const as = (uid: string) => env.authenticatedContext(uid).firestore();

  /** Aisyah's share, written past the rules. */
  const shareFor = (
    audienceIds: string[],
    { mode = 'live', ends = minutes(60) } = {},
  ) =>
    getFirestore(admin).doc('shares/aisyah').set({
      ownerId: 'aisyah',
      audienceIds,
      mode,
      startsAt: Timestamp.now(),
      expiresAt: Timestamp.fromDate(ends),
      untilStopped: false,
    });

  /** What the app publishes. */
  const publish = (uid = 'aisyah', extra: Record<string, unknown> = {}) =>
    setDoc(doc(as(uid), `positions/${uid}`), {
      lat: 3.111,
      lng: 101.666,
      accuracyM: 8,
      updatedAt: serverTimestamp(),
      ...extra,
    });

  /** A position already there, e.g. from before the share ended. */
  const seedPosition = () =>
    getFirestore(admin).doc('positions/aisyah').set({
      lat: 3.111,
      lng: 101.666,
      accuracyM: 8,
      updatedAt: Timestamp.now(),
    });

  const read = (uid: string) => getDoc(doc(as(uid), 'positions/aisyah'));

  beforeAll(async () => {
    env = await rulesEnv();
    admin = initializeApp({ projectId: 'demo-ctrlgo' }, 'positions-test');
  });
  afterAll(async () => {
    await env.cleanup();
    await deleteApp(admin);
  });
  beforeEach(() => env.clearFirestore());

  describe('publishing', () => {
    it('you can publish while sharing live', async () => {
      await shareFor(['weijie']);
      await assertSucceeds(publish());
    });

    it('not without a share', async () => {
      await assertFails(publish());
    });

    it('not after it ended', async () => {
      await shareFor(['weijie'], { ends: minutes(-1) });
      await assertFails(publish());
    });

    it('not while sharing ETA only', async () => {
      await shareFor(['weijie'], { mode: 'eta' });
      await assertFails(publish());
    });

    it("not someone else's", async () => {
      await shareFor(['weijie']);
      await assertFails(
        setDoc(doc(as('weijie'), 'positions/aisyah'), {
          lat: 0,
          lng: 0,
          accuracyM: 5,
          updatedAt: serverTimestamp(),
        }),
      );
    });

    it('with an optional battery level, 0 to 100', async () => {
      await shareFor(['weijie']);
      await assertSucceeds(publish('aisyah', { battery: 64 }));
      await assertFails(publish('aisyah', { battery: 140 }));
      await assertFails(publish('aisyah', { battery: 'full' }));
    });

    it('not off the planet, backdated or with extras', async () => {
      await shareFor(['weijie']);
      await assertFails(publish('aisyah', { lat: 91 }));
      await assertFails(
        publish('aisyah', {
          updatedAt: ClientTimestamp.fromDate(minutes(-30)),
        }),
      );
      await assertFails(publish('aisyah', { history: [] }));
    });
  });

  describe('reading', () => {
    beforeEach(async () => {
      await shareFor(['weijie']);
      await seedPosition();
    });

    it('the audience and the owner can read it', async () => {
      await assertSucceeds(read('weijie'));
      await assertSucceeds(read('aisyah'));
    });

    it('a non-audience user cannot', async () => {
      await assertFails(read('hafiz'));
      await assertFails(
        getDoc(doc(env.unauthenticatedContext().firestore(), 'positions/aisyah')),
      );
    });

    it('nor the audience once the share ends', async () => {
      await shareFor(['weijie'], { ends: minutes(-1) });
      await assertFails(read('weijie'));
    });

    it('nor an ETA-only audience', async () => {
      await shareFor(['weijie'], { mode: 'eta' });
      await assertFails(read('weijie'));
    });

    it('nor someone the owner blocked', async () => {
      await getFirestore(admin)
        .doc('blocks/aisyah_weijie')
        .set({ blockerId: 'aisyah', blockedId: 'weijie' });
      await assertFails(read('weijie'));
    });

    it('the audience can find the shares that include them', async () => {
      const shares = await assertSucceeds(
        getDocs(
          query(
            collection(as('weijie'), 'shares'),
            where('audienceIds', 'array-contains', 'weijie'),
          ),
        ),
      );
      expect(shares.size).toBe(1);
      await assertFails(getDocs(collection(as('weijie'), 'shares')));
    });

    it('the owner clears it when they stop', async () => {
      await assertFails(deleteDoc(doc(as('weijie'), 'positions/aisyah')));
      await assertSucceeds(deleteDoc(doc(as('aisyah'), 'positions/aisyah')));
    });
  });

  it('Stop all: the share and position go in one write, and so does access', async () => {
    await shareFor(['weijie', 'hafiz']);
    await seedPosition();
    const db = as('aisyah');
    const batch = writeBatch(db);
    batch.delete(doc(db, 'shares/aisyah'));
    batch.delete(doc(db, 'positions/aisyah'));
    await assertSucceeds(batch.commit());

    for (const uid of ['weijie', 'hafiz']) {
      await assertFails(getDoc(doc(as(uid), 'shares/aisyah')));
      await assertFails(read(uid));
    }
    const left = await getFirestore(admin).collection('shares').get();
    expect(left.size).toBe(0);
  });

  it('the owner can take someone out of the share', async () => {
    await shareFor(['weijie', 'hafiz']);
    await seedPosition();
    await assertSucceeds(
      updateDoc(doc(as('aisyah'), 'shares/aisyah'), { audienceIds: ['hafiz'] }),
    );
    await assertFails(read('weijie'));
    await assertSucceeds(read('hafiz'));
  });

  it('the expiry function deletes the position with the share', async () => {
    await shareFor(['weijie'], { ends: minutes(-1) });
    await seedPosition();
    await deleteExpiredShares(getFirestore(admin), new Date());
    const db = getFirestore(admin);
    expect((await db.doc('positions/aisyah').get()).exists).toBe(false);
  });
});
