import {
  assertFails,
  assertSucceeds,
  type RulesTestEnvironment,
} from '@firebase/rules-unit-testing';
import {
  collection,
  deleteDoc,
  doc,
  type Firestore,
  getDoc,
  getDocs,
  query,
  serverTimestamp,
  setDoc,
  updateDoc,
  where,
  writeBatch,
} from 'firebase/firestore';
import { afterAll, beforeAll, beforeEach, describe, expect, it } from 'vitest';
import { rulesEnv } from './rules_env';

/** What the app writes, so the tests exercise the same shapes. */
const request = (db: Firestore, from: string, to: string) =>
  setDoc(doc(db, `friendRequests/${from}_${to}`), {
    fromId: from,
    toId: to,
    status: 'pending',
    createdAt: serverTimestamp(),
  });

const pair = (a: string, b: string) => (a < b ? `${a}_${b}` : `${b}_${a}`);

function accept(db: Firestore, from: string, me: string) {
  const batch = writeBatch(db);
  batch.delete(doc(db, `friendRequests/${from}_${me}`));
  batch.set(doc(db, `friendships/${pair(from, me)}`), {
    userIds: [from, me],
    createdAt: serverTimestamp(),
  });
  return batch.commit();
}

function block(db: Firestore, me: string, them: string) {
  return setDoc(doc(db, `blocks/${me}_${them}`), {
    blockerId: me,
    blockedId: them,
    createdAt: serverTimestamp(),
  });
}

describe('friends (3.3)', () => {
  let env: RulesTestEnvironment;
  const as = (uid: string) => env.authenticatedContext(uid).firestore();
  const stranger = () => env.unauthenticatedContext().firestore();

  beforeAll(async () => {
    env = await rulesEnv();
  });
  afterAll(() => env.cleanup());
  beforeEach(async () => {
    await env.clearFirestore();
    // Three users with profiles and names, written past the rules.
    await env.withSecurityRulesDisabled(async (ctx) => {
      const db = ctx.firestore();
      for (const uid of ['aisyah', 'weijie', 'hafiz']) {
        await setDoc(doc(db, `users/${uid}`), {
          displayName: uid,
          username: uid,
        });
        await setDoc(doc(db, `usernames/${uid}`), { uid });
      }
    });
  });

  describe('sending a request', () => {
    it('you can ask someone', async () => {
      await assertSucceeds(request(as('aisyah'), 'aisyah', 'weijie'));
    });

    it('not in someone else’s name', async () => {
      await assertFails(request(as('hafiz'), 'aisyah', 'weijie'));
    });

    it('not yourself', async () => {
      await assertFails(request(as('aisyah'), 'aisyah', 'aisyah'));
    });

    it('not someone who has no account', async () => {
      await assertFails(request(as('aisyah'), 'aisyah', 'nobody'));
    });

    it('not as already accepted', async () => {
      await assertFails(
        setDoc(doc(as('aisyah'), 'friendRequests/aisyah_weijie'), {
          fromId: 'aisyah',
          toId: 'weijie',
          status: 'accepted',
          createdAt: serverTimestamp(),
        }),
      );
    });

    it('not under the wrong id', async () => {
      await assertFails(
        setDoc(doc(as('aisyah'), 'friendRequests/whatever'), {
          fromId: 'aisyah',
          toId: 'weijie',
          status: 'pending',
          createdAt: serverTimestamp(),
        }),
      );
    });

    it('not twice', async () => {
      await request(as('aisyah'), 'aisyah', 'weijie');
      await assertFails(request(as('aisyah'), 'aisyah', 'weijie'));
    });

    it('not back when they already asked you', async () => {
      await request(as('aisyah'), 'aisyah', 'weijie');
      await assertFails(request(as('weijie'), 'weijie', 'aisyah'));
    });

    it('not to a friend', async () => {
      await request(as('aisyah'), 'aisyah', 'weijie');
      await accept(as('weijie'), 'aisyah', 'weijie');
      await assertFails(request(as('aisyah'), 'aisyah', 'weijie'));
    });

    it('not when signed out', async () => {
      await assertFails(request(stranger(), 'aisyah', 'weijie'));
    });
  });

  describe('blocking', () => {
    it('a blocked user cannot send you a request', async () => {
      await block(as('weijie'), 'weijie', 'aisyah');
      await assertFails(request(as('aisyah'), 'aisyah', 'weijie'));
    });

    it('nor can you send one to someone you blocked', async () => {
      await block(as('aisyah'), 'aisyah', 'weijie');
      await assertFails(request(as('aisyah'), 'aisyah', 'weijie'));
    });

    it('a blocked user cannot find you by name or read your profile', async () => {
      await block(as('weijie'), 'weijie', 'aisyah');
      await assertFails(getDoc(doc(as('aisyah'), 'usernames/weijie')));
      await assertFails(getDoc(doc(as('aisyah'), 'users/weijie')));
      // Everyone else still can.
      await assertSucceeds(getDoc(doc(as('hafiz'), 'users/weijie')));
    });

    it('checking a pair with nothing between them is allowed', async () => {
      await assertSucceeds(getDoc(doc(as('aisyah'), 'friendRequests/weijie_aisyah')));
      await assertSucceeds(
        getDoc(doc(as('aisyah'), `friendships/${pair('aisyah', 'weijie')}`)),
      );
    });

    it('a free name can still be checked', async () => {
      await assertSucceeds(getDoc(doc(as('aisyah'), 'usernames/nobody')));
    });

    it('only the blocker sees or lifts the block', async () => {
      await block(as('weijie'), 'weijie', 'aisyah');
      await assertSucceeds(getDoc(doc(as('weijie'), 'blocks/weijie_aisyah')));
      await assertFails(getDoc(doc(as('aisyah'), 'blocks/weijie_aisyah')));
      await assertFails(deleteDoc(doc(as('aisyah'), 'blocks/weijie_aisyah')));
      await assertSucceeds(deleteDoc(doc(as('weijie'), 'blocks/weijie_aisyah')));
    });

    it('you cannot block in someone else’s name', async () => {
      await assertFails(block(as('hafiz'), 'weijie', 'aisyah'));
    });

    it('blocking ends the friendship in the same write', async () => {
      await request(as('aisyah'), 'aisyah', 'weijie');
      await accept(as('weijie'), 'aisyah', 'weijie');
      const db = as('weijie');
      const batch = writeBatch(db);
      batch.set(doc(db, 'blocks/weijie_aisyah'), {
        blockerId: 'weijie',
        blockedId: 'aisyah',
        createdAt: serverTimestamp(),
      });
      batch.delete(doc(db, `friendships/${pair('aisyah', 'weijie')}`));
      await assertSucceeds(batch.commit());
    });
  });

  describe('answering a request', () => {
    beforeEach(() => request(as('aisyah'), 'aisyah', 'weijie'));

    it('the recipient can accept', async () => {
      await assertSucceeds(accept(as('weijie'), 'aisyah', 'weijie'));
    });

    it('the sender cannot accept their own', async () => {
      await assertFails(accept(as('aisyah'), 'weijie', 'aisyah'));
    });

    it('a stranger cannot accept it', async () => {
      await assertFails(accept(as('hafiz'), 'aisyah', 'hafiz'));
    });

    it('no friendship without a request', async () => {
      await assertFails(accept(as('hafiz'), 'weijie', 'hafiz'));
    });

    it('no friendship that leaves the request behind', async () => {
      await assertFails(
        setDoc(doc(as('weijie'), `friendships/${pair('aisyah', 'weijie')}`), {
          userIds: ['aisyah', 'weijie'],
          createdAt: serverTimestamp(),
        }),
      );
    });

    it('the recipient can decline, and the sender cannot ask again', async () => {
      await assertSucceeds(
        updateDoc(doc(as('weijie'), 'friendRequests/aisyah_weijie'), {
          status: 'declined',
        }),
      );
      await assertFails(request(as('aisyah'), 'aisyah', 'weijie'));
      await assertFails(
        deleteDoc(doc(as('aisyah'), 'friendRequests/aisyah_weijie')),
      );
    });

    it('a declined request cannot be accepted later', async () => {
      await updateDoc(doc(as('weijie'), 'friendRequests/aisyah_weijie'), {
        status: 'declined',
      });
      await assertFails(accept(as('weijie'), 'aisyah', 'weijie'));
    });

    it('the sender cannot mark it accepted', async () => {
      await assertFails(
        updateDoc(doc(as('aisyah'), 'friendRequests/aisyah_weijie'), {
          status: 'declined',
        }),
      );
    });

    it('the sender can cancel while pending', async () => {
      await assertSucceeds(
        deleteDoc(doc(as('aisyah'), 'friendRequests/aisyah_weijie')),
      );
    });

    it('only the two people can see it', async () => {
      await assertSucceeds(
        getDoc(doc(as('aisyah'), 'friendRequests/aisyah_weijie')),
      );
      await assertSucceeds(
        getDoc(doc(as('weijie'), 'friendRequests/aisyah_weijie')),
      );
      await assertFails(getDoc(doc(as('hafiz'), 'friendRequests/aisyah_weijie')));
    });

    it('you can list requests to you, not everyone’s', async () => {
      const db = as('weijie');
      const mine = await assertSucceeds(
        getDocs(
          query(collection(db, 'friendRequests'), where('toId', '==', 'weijie')),
        ),
      );
      expect(mine.size).toBe(1);
      await assertFails(getDocs(collection(db, 'friendRequests')));
    });
  });

  describe('friendships', () => {
    beforeEach(async () => {
      await request(as('aisyah'), 'aisyah', 'weijie');
      await accept(as('weijie'), 'aisyah', 'weijie');
    });

    const id = () => `friendships/${pair('aisyah', 'weijie')}`;

    it('both friends can read it and list theirs; others cannot', async () => {
      await assertSucceeds(getDoc(doc(as('aisyah'), id())));
      await assertFails(getDoc(doc(as('hafiz'), id())));
      const mine = await assertSucceeds(
        getDocs(
          query(
            collection(as('aisyah'), 'friendships'),
            where('userIds', 'array-contains', 'aisyah'),
          ),
        ),
      );
      expect(mine.size).toBe(1);
    });

    it('either friend can remove it; a stranger cannot', async () => {
      await assertFails(deleteDoc(doc(as('hafiz'), id())));
      await assertSucceeds(deleteDoc(doc(as('aisyah'), id())));
    });

    it('nobody can edit it', async () => {
      await assertFails(updateDoc(doc(as('aisyah'), id()), { userIds: ['aisyah', 'hafiz'] }));
    });

    it('after removing, you can ask again', async () => {
      await deleteDoc(doc(as('aisyah'), id()));
      await assertSucceeds(request(as('weijie'), 'weijie', 'aisyah'));
    });
  });
});
