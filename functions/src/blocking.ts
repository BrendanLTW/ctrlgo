import { FieldValue, type Firestore } from 'firebase-admin/firestore';

const pair = (a: string, b: string) => (a < b ? `${a}_${b}` : `${b}_${a}`);

/**
 * What a block means, done on the server so a modified app can't skip it
 * (PRD §9): the blocked user leaves the blocker's share (which ends if
 * they were its only audience), and any friendship or request between the
 * two goes. Rules can't check blocks inside a query, so this is what keeps
 * a blocked user from listing the blocker's share.
 */
export async function enforceBlock(
  db: Firestore,
  blockerId: string,
  blockedId: string,
): Promise<void> {
  await db.runTransaction(async (tx) => {
    const shareRef = db.doc(`shares/${blockerId}`);
    const share = await tx.get(shareRef);
    const audience = (share.get('audienceIds') as string[] | undefined) ?? [];
    if (audience.includes(blockedId)) {
      if (audience.length === 1) {
        tx.delete(shareRef);
        tx.delete(db.doc(`positions/${blockerId}`));
      } else {
        tx.update(shareRef, {
          audienceIds: FieldValue.arrayRemove(blockedId),
        });
      }
    }
    tx.delete(db.doc(`friendships/${pair(blockerId, blockedId)}`));
    tx.delete(db.doc(`friendRequests/${blockerId}_${blockedId}`));
    tx.delete(db.doc(`friendRequests/${blockedId}_${blockerId}`));
  });
}
