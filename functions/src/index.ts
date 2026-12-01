// ctrlGo Cloud Functions (PRD §9): expiring shares and groups, report
// confidence, arrival notifications, server-side blocking. Each lands with
// its task.
import { initializeApp } from 'firebase-admin/app';
import { getFirestore } from 'firebase-admin/firestore';
import { logger } from 'firebase-functions';
import { onSchedule } from 'firebase-functions/scheduler';
import { deleteExpiredShares } from './shares';

initializeApp();

/** Every minute, delete shares that have ended (3.4). */
export const expireShares = onSchedule('every 1 minutes', async () => {
  const n = await deleteExpiredShares(getFirestore(), new Date());
  if (n > 0) logger.info(`Deleted ${n} expired shares`);
});
