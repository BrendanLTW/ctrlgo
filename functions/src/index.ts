// ctrlGo Cloud Functions (PRD §9): expiring shares and groups, report
// confidence, arrival notifications, server-side blocking. Each lands with
// its task.
import { initializeApp } from 'firebase-admin/app';
import { getFirestore } from 'firebase-admin/firestore';
import { logger } from 'firebase-functions';
import { onDocumentCreated } from 'firebase-functions/firestore';
import { onSchedule } from 'firebase-functions/scheduler';
import { enforceBlock } from './blocking';
import { deleteExpiredShares } from './shares';

initializeApp();

/** Every minute, delete shares that have ended (3.4). */
export const expireShares = onSchedule('every 1 minutes', async () => {
  const n = await deleteExpiredShares(getFirestore(), new Date());
  if (n > 0) logger.info(`Deleted ${n} expired shares`);
});

/** A new block takes effect on the server too (Phase 3 security gate). */
export const onBlock = onDocumentCreated('blocks/{id}', async (event) => {
  const d = event.data?.data();
  if (d == null) return;
  await enforceBlock(getFirestore(), d.blockerId as string, d.blockedId as string);
});
