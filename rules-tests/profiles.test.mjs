import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { after, before, beforeEach, test } from 'node:test';
import {
  assertFails,
  assertSucceeds,
  initializeTestEnvironment,
} from '@firebase/rules-unit-testing';
import { doc, getDoc, setDoc, updateDoc } from 'firebase/firestore';

let environment;
const sampleProfile = { name: 'Demo Student' };

before(async () => {
  environment = await initializeTestEnvironment({
    projectId: 'demo-study-group-finder',
    firestore: {
      host: '127.0.0.1',
      port: 8081,
      rules: readFileSync(new URL('../firestore.rules', import.meta.url), 'utf8'),
    },
  });
});

beforeEach(async () => {
  await environment.clearFirestore();
});

after(async () => {
  await environment?.cleanup();
});

async function seedAliceProfile() {
  await environment.withSecurityRulesDisabled(async (context) => {
    await setDoc(doc(context.firestore(), 'profiles', 'alice'), sampleProfile);
  });
}

test('a signed-in owner can create, read, and update their profile', async () => {
  const db = environment.authenticatedContext('alice').firestore();
  const profile = doc(db, 'profiles', 'alice');

  await assertSucceeds(setDoc(profile, sampleProfile));
  await assertSucceeds(updateDoc(profile, { name: 'Updated Demo Student' }));
  const snapshot = await assertSucceeds(getDoc(profile));
  assert.equal(snapshot.data().name, 'Updated Demo Student');
});

test('a different signed-in user cannot read or update the profile', async () => {
  await seedAliceProfile();
  const db = environment.authenticatedContext('bob').firestore();
  const profile = doc(db, 'profiles', 'alice');

  await assertFails(getDoc(profile));
  await assertFails(updateDoc(profile, { name: 'Other Demo Student' }));
});

test('a signed-out visitor cannot read a profile or create one', async () => {
  await seedAliceProfile();
  const db = environment.unauthenticatedContext().firestore();

  await assertFails(getDoc(doc(db, 'profiles', 'alice')));
  await assertFails(setDoc(doc(db, 'profiles', 'visitor'), sampleProfile));
});
