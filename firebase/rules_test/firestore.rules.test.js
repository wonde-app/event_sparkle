import { readFileSync } from 'node:fs';
import { resolve, dirname } from 'node:path';
import { fileURLToPath } from 'node:url';
import { after, before, beforeEach, describe, test } from 'node:test';
import assert from 'node:assert/strict';
import {
  initializeTestEnvironment,
  assertFails,
  assertSucceeds,
} from '@firebase/rules-unit-testing';

const __dirname = dirname(fileURLToPath(import.meta.url));
const rules = readFileSync(resolve(__dirname, '../../firestore.rules'), 'utf8');

let testEnv;

before(async () => {
  testEnv = await initializeTestEnvironment({
    projectId: 'event-sparkle-rules-test',
    firestore: {
      rules,
      host: '127.0.0.1',
      port: 8080,
    },
  });
});

after(async () => {
  await testEnv?.cleanup();
});

beforeEach(async () => {
  await testEnv.clearFirestore();
});

function authedDb(uid, email = `${uid}@test.com`) {
  return testEnv.authenticatedContext(uid, { email }).firestore();
}

function adminDb() {
  return authedDb('admin1');
}

async function seedUser(uid, role, email = `${uid}@test.com`) {
  await testEnv.withSecurityRulesDisabled(async (ctx) => {
    await ctx.firestore().collection('users').doc(uid).set({
      uid,
      fullName: 'Test User',
      email,
      role,
      profileImage: null,
      isVerified: role === 'admin',
      onboardingComplete: true,
      createdAt: new Date(),
      updatedAt: new Date(),
    });
  });
}

async function seedPublishedEvent(eventId, organizerId) {
  await testEnv.withSecurityRulesDisabled(async (ctx) => {
    await ctx.firestore().collection('events').doc(eventId).set({
      eventId,
      title: 'Test Event',
      description: 'Desc',
      category: 'music',
      organizerId,
      organizerName: 'Org',
      bannerUrl: '',
      location: 'NYC',
      latitude: 0,
      longitude: 0,
      eventDate: new Date('2026-12-01'),
      ticketPrice: 10,
      capacity: 100,
      ticketsSold: 0,
      status: 'published',
      createdAt: new Date(),
    });
  });
}

describe('users collection', () => {
  test('non-admin cannot read another user profile', async () => {
    await seedUser('user1', 'user');
    await seedUser('user2', 'user');

    const db = authedDb('user1');
    await assertFails(db.collection('users').doc('user2').get());
  });

  test('user cannot set role admin on create', async () => {
    const db = authedDb('hacker');
    await assertFails(
      db.collection('users').doc('hacker').set({
        uid: 'hacker',
        fullName: 'Hacker',
        email: 'hacker@test.com',
        role: 'admin',
        profileImage: null,
        isVerified: true,
        onboardingComplete: true,
        createdAt: new Date(),
        updatedAt: new Date(),
      }),
    );
  });

  test('admin can verify organizer', async () => {
    await seedUser('admin1', 'admin');
    await seedUser('org1', 'organizer');

    const db = adminDb();
    await assertSucceeds(
      db.collection('users').doc('org1').update({
        isVerified: true,
        updatedAt: new Date(),
      }),
    );
  });
});

describe('events collection', () => {
  test('organizer cannot update another organizers event', async () => {
    await seedUser('org1', 'organizer');
    await seedUser('org2', 'organizer');
    await seedPublishedEvent('evt1', 'org1');

    const db = authedDb('org2');
    await assertFails(
      db.collection('events').doc('evt1').update({ title: 'Hijacked' }),
    );
  });

  test('client cannot set ticketsSold on event update', async () => {
    await seedUser('org1', 'organizer');
    await seedPublishedEvent('evt1', 'org1');

    const db = authedDb('org1');
    const snap = await db.collection('events').doc('evt1').get();
    const data = snap.data();
    await assertFails(
      db.collection('events').doc('evt1').update({
        ...data,
        ticketsSold: 999,
      }),
    );
  });
});

describe('bookings collection', () => {
  test('booker cannot change qrToken on update', async () => {
    await seedUser('user1', 'user');
    await seedUser('org1', 'organizer');
    await seedPublishedEvent('evt1', 'org1');

    await testEnv.withSecurityRulesDisabled(async (ctx) => {
      await ctx.firestore().collection('bookings').doc('user1_evt1').set({
        bookingId: 'user1_evt1',
        userId: 'user1',
        eventId: 'evt1',
        qrToken: 'original-token',
        checkedIn: false,
        bookingStatus: 'confirmed',
        bookingDate: new Date(),
        quantity: 1,
        totalPrice: 10,
      });
    });

    const db = authedDb('user1');
    await assertFails(
      db.collection('bookings').doc('user1_evt1').update({
        qrToken: 'forged-token',
        bookingStatus: 'cancelled',
      }),
    );
  });
});

describe('notifications collection', () => {
  test('notification fan-out denied without booking doc', async () => {
    await seedUser('org1', 'organizer');
    await seedPublishedEvent('evt1', 'org1');

    const db = authedDb('org1');
    await assertFails(
      db.collection('notifications').doc('n1').set({
        notificationId: 'n1',
        userId: 'user1',
        type: 'organizer_announcement',
        title: 'Hi',
        message: 'Hello',
        read: false,
        createdAt: new Date(),
        metadata: { eventId: 'evt1' },
      }),
    );
  });

  test('notification userId cannot be changed on update', async () => {
    await seedUser('user1', 'user');

    await testEnv.withSecurityRulesDisabled(async (ctx) => {
      await ctx.firestore().collection('notifications').doc('n1').set({
        notificationId: 'n1',
        userId: 'user1',
        type: 'system',
        title: 'Hi',
        message: 'Hello',
        read: false,
        createdAt: new Date(),
      });
    });

    const db = authedDb('user1');
    await assertFails(
      db.collection('notifications').doc('n1').update({
        userId: 'user2',
        read: true,
      }),
    );
  });

  test('only read field may change on notification update', async () => {
    await seedUser('user1', 'user');

    await testEnv.withSecurityRulesDisabled(async (ctx) => {
      await ctx.firestore().collection('notifications').doc('n1').set({
        notificationId: 'n1',
        userId: 'user1',
        type: 'system',
        title: 'Hi',
        message: 'Hello',
        read: false,
        createdAt: new Date(),
      });
    });

    const db = authedDb('user1');
    await assertSucceeds(
      db.collection('notifications').doc('n1').update({ read: true }),
    );
  });
});
