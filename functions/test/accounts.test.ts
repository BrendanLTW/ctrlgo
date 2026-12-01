import {
  assertFails,
  assertSucceeds,
  type RulesTestEnvironment,
} from '@firebase/rules-unit-testing';
import {
  deleteDoc,
  doc,
  type Firestore,
  getDoc,
  serverTimestamp,
  setDoc,
  updateDoc,
  writeBatch,
} from 'firebase/firestore';
import { afterAll, beforeAll, beforeEach, describe, it } from 'vitest';
import { rulesEnv } from './rules_env';

/** What the app does on sign-up: profile and username in one batch. */
function claim(db: Firestore, uid: string, username: string, name = 'Aisyah') {
  const batch = writeBatch(db);
  batch.set(doc(db, `users/${uid}`), {
    displayName: name,
    username,
    createdAt: serverTimestamp(),
  });
  batch.set(doc(db, `usernames/${username}`), { uid });
  return batch.commit();
}

describe('accounts and usernames (3.2)', () => {
  let env: RulesTestEnvironment;
  const as = (uid: string) => env.authenticatedContext(uid).firestore();

  beforeAll(async () => {
    env = await rulesEnv();
  });
  afterAll(() => env.cleanup());
  beforeEach(() => env.clearFirestore());

  describe('claiming a username', () => {
    it('you can claim a free name for yourself', async () => {
      await assertSucceeds(claim(as('aisyah'), 'aisyah', 'aisyah.r'));
    });

    it('a name already taken cannot be taken again', async () => {
      await assertSucceeds(claim(as('aisyah'), 'aisyah', 'aisyah.r'));
      await assertFails(claim(as('weijie'), 'weijie', 'aisyah.r', 'Wei Jie'));
    });

    it('nor overwritten directly', async () => {
      await assertSucceeds(claim(as('aisyah'), 'aisyah', 'aisyah.r'));
      await assertFails(
        setDoc(doc(as('weijie'), 'usernames/aisyah.r'), { uid: 'weijie' }),
      );
    });

    it('not for someone else', async () => {
      const db = as('weijie');
      const batch = writeBatch(db);
      batch.set(doc(db, 'usernames/aisyah.r'), { uid: 'aisyah' });
      await assertFails(batch.commit());
    });

    it('not without a profile that points at it', async () => {
      await assertFails(
        setDoc(doc(as('aisyah'), 'usernames/aisyah.r'), { uid: 'aisyah' }),
      );
    });

    for (const bad of ['Aisyah', 'ai', 'a'.repeat(21), 'ai syah', 'ai-syah']) {
      it(`not an invalid name: "${bad}"`, async () => {
        await assertFails(claim(as('aisyah'), 'aisyah', bad));
      });
    }

    it('not when signed out', async () => {
      await assertFails(
        claim(env.unauthenticatedContext().firestore(), 'aisyah', 'aisyah.r'),
      );
    });
  });

  describe('profiles', () => {
    beforeEach(async () => {
      await claim(as('aisyah'), 'aisyah', 'aisyah.r');
    });

    it('you can edit your own', async () => {
      await assertSucceeds(
        updateDoc(doc(as('aisyah'), 'users/aisyah'), {
          displayName: 'Aisyah Rahman',
        }),
      );
    });

    it('someone else cannot edit yours', async () => {
      await assertFails(
        updateDoc(doc(as('weijie'), 'users/aisyah'), {
          displayName: 'Hacked',
        }),
      );
    });

    it('nor create one in your name', async () => {
      await assertFails(
        setDoc(doc(as('weijie'), 'users/aisyah'), {
          displayName: 'Fake',
          username: 'aisyah.r',
          createdAt: serverTimestamp(),
        }),
      );
    });

    it('a profile cannot claim a name reserved to someone else', async () => {
      await assertFails(
        setDoc(doc(as('weijie'), 'users/weijie'), {
          displayName: 'Wei Jie',
          username: 'aisyah.r',
          createdAt: serverTimestamp(),
        }),
      );
    });

    it('no extra fields', async () => {
      await assertFails(
        updateDoc(doc(as('aisyah'), 'users/aisyah'), { isAdmin: true }),
      );
    });

    it('signed-in users can read profiles; strangers cannot', async () => {
      await assertSucceeds(getDoc(doc(as('weijie'), 'users/aisyah')));
      await assertFails(
        getDoc(doc(env.unauthenticatedContext().firestore(), 'users/aisyah')),
      );
    });

    it('nobody deletes a profile directly', async () => {
      await assertFails(deleteDoc(doc(as('aisyah'), 'users/aisyah')));
    });
  });

  describe('changing your username', () => {
    beforeEach(async () => {
      await claim(as('aisyah'), 'aisyah', 'aisyah.r');
    });

    it('swap old for new in one batch', async () => {
      const db = as('aisyah');
      const batch = writeBatch(db);
      batch.update(doc(db, 'users/aisyah'), { username: 'aisyah.kl' });
      batch.set(doc(db, 'usernames/aisyah.kl'), { uid: 'aisyah' });
      batch.delete(doc(db, 'usernames/aisyah.r'));
      await assertSucceeds(batch.commit());
    });

    it("cannot free someone else's name", async () => {
      await claim(as('weijie'), 'weijie', 'weijie.t', 'Wei Jie');
      await assertFails(deleteDoc(doc(as('aisyah'), 'usernames/weijie.t')));
    });

    it('cannot free the name your profile still uses', async () => {
      await assertFails(deleteDoc(doc(as('aisyah'), 'usernames/aisyah.r')));
    });
  });
});
