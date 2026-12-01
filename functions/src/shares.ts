import { type Firestore, Timestamp } from 'firebase-admin/firestore';

/**
 * Deletes every share that has ended by [now], and the owner's last
 * position with it. Returns how many shares. The rules
 * already hide an ended share from its audience; this removes it.
 */
export async function deleteExpiredShares(
  db: Firestore,
  now: Date,
): Promise<number> {
  const ended = await db
    .collection('shares')
    .where('expiresAt', '<=', Timestamp.fromDate(now))
    .get();
  const writer = db.bulkWriter();
  for (const doc of ended.docs) {
    void writer.delete(doc.ref);
    // Its position goes with it.
    void writer.delete(db.doc(`positions/${doc.id}`));
  }
  await writer.close();
  return ended.size;
}
