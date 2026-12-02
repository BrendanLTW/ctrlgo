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
  where,
} from 'firebase/firestore';
import { afterAll, beforeAll, beforeEach, describe, expect, it } from 'vitest';
import { enforceBlock } from '../src/blocking';
import { rulesEnv } from './rules_env';

/**
 * PLAN Phase 3 security gate: for every collection, what the owner, the
 * audience, a stranger, a signed-out visitor and a blocked user can read.
 * The other test files cover writes in depth; this one is the matrix.
 *
 * Cast: Aisyah owns everything. Wei Jie is her friend and audience. Hafiz
 * is a signed-in stranger. Daniel was her friend and audience, then she
 * blocked him.
 */
describe('security gate: who can read what', () => {
  let env: RulesTestEnvironment;
  let admin: App;
  const as = (uid: string) => env.authenticatedContext(uid).firestore();
  const anon = () => env.unauthenticatedContext().firestore();
  const pair = (a: string, b: string) => (a < b ? `${a}_${b}` : `${b}_${a}`);

  beforeAll(async () => {
    env = await rulesEnv();
    admin = initializeApp({ projectId: 'demo-ctrlgo' }, 'gate-test');
  });
  afterAll(async () => {
    await env.cleanup();
    await deleteApp(admin);
  });

  beforeEach(async () => {
    await env.clearFirestore();
    const db = getFirestore(admin);
    const soon = Timestamp.fromDate(new Date(Date.now() + 3600_000));
    for (const uid of ['aisyah', 'weijie', 'hafiz', 'daniel']) {
      await db.doc(`users/${uid}`).set({ displayName: uid, username: uid });
      await db.doc(`usernames/${uid}`).set({ uid });
    }
    for (const friend of ['weijie', 'daniel']) {
      await db.doc(`friendships/${pair('aisyah', friend)}`).set({
        userIds: ['aisyah', friend],
        createdAt: Timestamp.now(),
      });
    }
    await db.doc('friendRequests/aisyah_hafiz').set({
      fromId: 'aisyah',
      toId: 'hafiz',
      status: 'pending',
      createdAt: Timestamp.now(),
    });
    await db.doc('shares/aisyah').set({
      ownerId: 'aisyah',
      audienceIds: ['weijie', 'daniel'],
      mode: 'live',
      startsAt: Timestamp.now(),
      expiresAt: soon,
      untilStopped: false,
    });
    await db.doc('positions/aisyah').set({
      lat: 3.111,
      lng: 101.666,
      accuracyM: 8,
      updatedAt: Timestamp.now(),
    });
    // The block, as the app writes it; then what the server does about it.
    await db.doc('blocks/aisyah_daniel').set({
      blockerId: 'aisyah',
      blockedId: 'daniel',
      createdAt: Timestamp.now(),
    });
    await enforceBlock(db, 'aisyah', 'daniel');
  });

  const read = (db: ReturnType<typeof as>, path: string) =>
    getDoc(doc(db, path));

  it('users/aisyah: owner, friends and strangers yes; signed out and blocked no', async () => {
    await assertSucceeds(read(as('aisyah'), 'users/aisyah'));
    await assertSucceeds(read(as('weijie'), 'users/aisyah'));
    await assertSucceeds(read(as('hafiz'), 'users/aisyah'));
    await assertFails(read(anon(), 'users/aisyah'));
    await assertFails(read(as('daniel'), 'users/aisyah'));
  });

  it('usernames/aisyah: signed in yes; signed out and blocked no', async () => {
    await assertSucceeds(read(as('aisyah'), 'usernames/aisyah'));
    await assertSucceeds(read(as('weijie'), 'usernames/aisyah'));
    await assertSucceeds(read(as('hafiz'), 'usernames/aisyah'));
    await assertFails(read(anon(), 'usernames/aisyah'));
    await assertFails(read(as('daniel'), 'usernames/aisyah'));
  });

  it('friendRequests: the two people only', async () => {
    const path = 'friendRequests/aisyah_hafiz';
    await assertSucceeds(read(as('aisyah'), path));
    await assertSucceeds(read(as('hafiz'), path));
    await assertFails(read(as('weijie'), path));
    await assertFails(read(anon(), path));
    await assertFails(read(as('daniel'), path));
  });

  it('friendships: the two friends only; blocking ended Daniel’s', async () => {
    const path = `friendships/${pair('aisyah', 'weijie')}`;
    await assertSucceeds(read(as('aisyah'), path));
    await assertSucceeds(read(as('weijie'), path));
    await assertFails(read(as('hafiz'), path));
    await assertFails(read(anon(), path));
    await assertFails(read(as('daniel'), path));
    // Gone, not just hidden.
    const blocked = await getFirestore(admin)
      .doc(`friendships/${pair('aisyah', 'daniel')}`)
      .get();
    expect(blocked.exists).toBe(false);
    // And Daniel lists no friendship with her.
    const his = await assertSucceeds(
      getDocs(
        query(
          collection(as('daniel'), 'friendships'),
          where('userIds', 'array-contains', 'daniel'),
        ),
      ),
    );
    expect(his.size).toBe(0);
  });

  it('blocks: the blocker only; never the blocked user or anyone else', async () => {
    const path = 'blocks/aisyah_daniel';
    await assertSucceeds(read(as('aisyah'), path));
    await assertFails(read(as('daniel'), path));
    await assertFails(read(as('weijie'), path));
    await assertFails(read(as('hafiz'), path));
    await assertFails(read(anon(), path));
    await assertFails(deleteDoc(doc(as('hafiz'), path)));
  });

  it('shares/aisyah: owner and audience; not strangers or the blocked user', async () => {
    await assertSucceeds(read(as('aisyah'), 'shares/aisyah'));
    await assertSucceeds(read(as('weijie'), 'shares/aisyah'));
    await assertFails(read(as('hafiz'), 'shares/aisyah'));
    await assertFails(read(anon(), 'shares/aisyah'));
    await assertFails(read(as('daniel'), 'shares/aisyah'));
  });

  it('shares, listed: the blocked user finds nothing (server enforcement)', async () => {
    const list = (uid: string) =>
      getDocs(
        query(
          collection(as(uid), 'shares'),
          where('audienceIds', 'array-contains', uid),
        ),
      );
    expect((await assertSucceeds(list('weijie'))).size).toBe(1);
    expect((await assertSucceeds(list('daniel'))).size).toBe(0);
    expect((await assertSucceeds(list('hafiz'))).size).toBe(0);
    const share = await getFirestore(admin).doc('shares/aisyah').get();
    expect(share.get('audienceIds')).toEqual(['weijie']);
  });

  it('positions/aisyah: owner and live audience; not strangers or the blocked user', async () => {
    await assertSucceeds(read(as('aisyah'), 'positions/aisyah'));
    await assertSucceeds(read(as('weijie'), 'positions/aisyah'));
    await assertFails(read(as('hafiz'), 'positions/aisyah'));
    await assertFails(read(anon(), 'positions/aisyah'));
    await assertFails(read(as('daniel'), 'positions/aisyah'));
  });

  it('enforcing a block ends a share whose only audience was them', async () => {
    const db = getFirestore(admin);
    await db.doc('shares/aisyah').update({ audienceIds: ['weijie'] });
    await db.doc('blocks/aisyah_weijie').set({
      blockerId: 'aisyah',
      blockedId: 'weijie',
      createdAt: Timestamp.now(),
    });
    await enforceBlock(db, 'aisyah', 'weijie');
    expect((await db.doc('shares/aisyah').get()).exists).toBe(false);
    expect((await db.doc('positions/aisyah').get()).exists).toBe(false);
  });

  it('enforcing a block clears requests both ways', async () => {
    const db = getFirestore(admin);
    await enforceBlock(db, 'aisyah', 'hafiz');
    expect((await db.doc('friendRequests/aisyah_hafiz').get()).exists).toBe(
      false,
    );
  });
});
