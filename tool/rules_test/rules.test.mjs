// Runs firestore.rules against the Firestore emulator: `npm test` in here.
import { after, before, beforeEach, test } from 'node:test';
import { readFileSync } from 'node:fs';
import {
  assertFails, assertSucceeds, initializeTestEnvironment,
} from '@firebase/rules-unit-testing';
import {
  Bytes, collection, deleteDoc, doc, getDoc, getDocs, serverTimestamp, setDoc,
  Timestamp,
} from 'firebase/firestore';

const name = '2027-01-02_0b5f9b3e-6d0c-4a7e-9f43-2f6f0f4b7a11';
const now = () => Math.floor(Date.now() / 1000);

let env;
before(async () => {
  env = await initializeTestEnvironment({
    projectId: 'demo-productive-muslim',
    firestore: {
      rules: readFileSync(new URL('../../firestore.rules', import.meta.url), 'utf8'),
    },
  });
});
after(() => env.cleanup());
beforeEach(() => env.clearFirestore());

/** Someone who signed in with Google at [auth_time]. */
const person = (uid, { auth_time = now(), provider = 'google.com' } = {}) =>
  env.authenticatedContext(uid, {
    auth_time, firebase: { sign_in_provider: provider },
  }).firestore();

const backup = (userId, changes = {}) => ({
  userId,
  createdAt: '2027-01-02T09:00:00.000',
  appVersion: '1.0.0',
  habitCount: 3,
  data: Bytes.fromUint8Array(new Uint8Array([1, 2, 3])),
  ...changes,
});
const backupOf = (db, uid, id = name) => doc(db, `users/${uid}/backups/${id}`);
const sessionsOf = (db, uid) => doc(db, `users/${uid}/security/sessions`);

const seed = (write) =>
  env.withSecurityRulesDisabled((context) => write(context.firestore()));

test('people read, write and delete their own backups', async () => {
  const db = person('amal');
  await assertSucceeds(setDoc(backupOf(db, 'amal'), backup('amal')));
  await assertSucceeds(setDoc(backupOf(db, 'amal'), backup('amal', { habitCount: 4 })));
  await assertSucceeds(getDocs(collection(db, 'users/amal/backups')));
  await assertSucceeds(deleteDoc(backupOf(db, 'amal')));
});

test('nobody reaches the backups of another person', async () => {
  await seed((db) => setDoc(backupOf(db, 'amal'), backup('amal')));
  for (const db of [
    person('omar'),
    person('amal', { provider: 'anonymous' }),
    env.unauthenticatedContext().firestore(),
  ]) {
    await assertFails(getDoc(backupOf(db, 'amal')));
    await assertFails(getDocs(collection(db, 'users/amal/backups')));
    await assertFails(setDoc(backupOf(db, 'amal'), backup('amal')));
    await assertFails(deleteDoc(backupOf(db, 'amal')));
  }
});

test('only something that looks like a backup is stored', async () => {
  const db = person('amal');
  const wrong = [
    backup('omar'),
    backup('amal', { extra: 1 }),
    backup('amal', { data: 'text' }),
    backup('amal', { habitCount: -1 }),
    backup('amal', { data: Bytes.fromUint8Array(new Uint8Array(1000001)) }),
  ];
  for (const d of wrong) await assertFails(setDoc(backupOf(db, 'amal'), d));
  await assertFails(setDoc(backupOf(db, 'amal', 'anything'), backup('amal')));
  await assertFails(setDoc(doc(db, 'users/amal'), { a: 1 }));
  await assertFails(setDoc(doc(db, 'other/place'), { a: 1 }));
});

test('signing out everywhere closes older sessions and not newer ones', async () => {
  const stolen = person('amal', { auth_time: now() - 3600 });
  await assertSucceeds(setDoc(backupOf(stolen, 'amal'), backup('amal')));

  const own = person('amal', { auth_time: now() - 60 });
  await assertSucceeds(setDoc(sessionsOf(own, 'amal'), { validAfter: serverTimestamp() }));

  for (const db of [stolen, own]) {
    await assertFails(getDoc(backupOf(db, 'amal')));
    await assertFails(getDocs(collection(db, 'users/amal/backups')));
    await assertFails(setDoc(backupOf(db, 'amal'), backup('amal')));
    await assertFails(deleteDoc(backupOf(db, 'amal')));
    // A phone may still find out that its session has ended.
    await assertSucceeds(getDoc(sessionsOf(db, 'amal')));
  }
  await assertSucceeds(getDoc(backupOf(person('amal', { auth_time: now() + 2 }), 'amal')));
});

test('a closed session cannot open itself again or close newer ones', async () => {
  await seed((db) => setDoc(sessionsOf(db, 'amal'), { validAfter: Timestamp.now() }));
  const closed = person('amal', { auth_time: now() - 100 });
  await assertFails(deleteDoc(sessionsOf(closed, 'amal')));
  await assertFails(setDoc(sessionsOf(closed, 'amal'), { validAfter: serverTimestamp() }));
  await assertFails(setDoc(sessionsOf(closed, 'amal'), { validAfter: new Timestamp(1, 0) }));
});

test('the time is the server\'s and belongs to one person', async () => {
  const db = person('amal');
  await assertFails(setDoc(sessionsOf(db, 'amal'), { validAfter: new Timestamp(1, 0) }));
  await assertFails(setDoc(sessionsOf(db, 'amal'), { validAfter: serverTimestamp(), more: 1 }));
  const other = person('omar');
  await assertFails(setDoc(sessionsOf(other, 'amal'), { validAfter: serverTimestamp() }));
  await assertFails(getDoc(sessionsOf(other, 'amal')));
});

test('the time is erased only right after signing in', async () => {
  await seed((db) => setDoc(sessionsOf(db, 'amal'), { validAfter: new Timestamp(1, 0) }));
  await assertFails(deleteDoc(sessionsOf(person('amal', { auth_time: now() - 400 }), 'amal')));
  await assertSucceeds(deleteDoc(sessionsOf(person('amal'), 'amal')));
});
