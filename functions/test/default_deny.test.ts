import { assertFails } from '@firebase/rules-unit-testing';
import type { RulesTestEnvironment } from '@firebase/rules-unit-testing';
import { doc, getDoc, setDoc } from 'firebase/firestore';
import { afterAll, beforeAll, beforeEach, describe, it } from 'vitest';
import { rulesEnv } from './rules_env';

// Until a collection is opened on purpose, nobody can touch anything.
describe('default deny', () => {
  let env: RulesTestEnvironment;

  beforeAll(async () => {
    env = await rulesEnv();
  });
  afterAll(() => env.cleanup());
  beforeEach(() => env.clearFirestore());

  it('a stranger cannot read', async () => {
    const db = env.unauthenticatedContext().firestore();
    await assertFails(getDoc(doc(db, 'users/aisyah')));
  });

  it('a signed-in user cannot write', async () => {
    const db = env.authenticatedContext('aisyah').firestore();
    await assertFails(setDoc(doc(db, 'users/aisyah'), { name: 'Aisyah' }));
  });
});
