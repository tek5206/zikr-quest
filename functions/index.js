/**
 * Server-side leaderboard anti-cheat, second layer.
 *
 * firestore.rules already rejects the obvious cheat (hand-editing the
 * profiles/{uid} document to an absurd number, e.g. via the Firestore REST
 * API) with field-level checks and a flat per-write delta cap. What rules
 * *can't* easily express is a cap that scales with real elapsed time — a
 * patient cheat could still stay under the flat cap across many small
 * writes spaced a few seconds apart. This function adds that: it compares
 * each write's totalAllTime jump against how much time has actually passed
 * (by server timestamp) since the previous write, using a generous
 * max-taps-per-second ceiling, and reverts the counters (not the whole
 * document) if a write is implausible given the time elapsed. Reverted
 * writes are logged to profileAbuseLog/ for manual review rather than
 * silently discarded.
 *
 * Deliberately NOT a blocking (onCall) check — the client keeps writing
 * directly to profiles/{uid} (see FirestoreRepository.syncPublicProfile),
 * and this trigger runs just after, fixing up anything implausible. That
 * means a cheat value is briefly visible before being reverted (usually
 * well under a second), which is an accepted trade-off for not having to
 * change the client's write path.
 *
 * Requires the Firebase project to be on the Blaze (pay-as-you-go) plan —
 * Firestore-triggered Cloud Functions aren't available on the free Spark
 * plan. Deploy with: firebase deploy --only functions
 */

const {onDocumentWritten} = require('firebase-functions/v2/firestore');
const {logger} = require('firebase-functions');
const admin = require('firebase-admin');

admin.initializeApp();
const db = admin.firestore();

// Generous ceiling: no legitimate user is tapping faster than this,
// sustained, for as long as the elapsed gap between writes suggests.
const MAX_DHIKR_PER_SECOND = 10;
// Writes can legitimately land within a second or two of each other (e.g.
// app-open sync immediately followed by a goal-completion sync) even when
// no real time has passed to "earn" a jump from offline counting — allow a
// small flat floor on top of the time-scaled allowance so those aren't
// flagged.
const MIN_ALLOWANCE = 3000;

exports.guardProfileWrite = onDocumentWritten('profiles/{uid}', async (event) => {
  const before = event.data?.before?.data();
  const after = event.data?.after?.data();
  if (!after) return; // document deleted — nothing to validate
  if (!before) return; // first-ever write — firestore.rules already caps this

  const beforeTotal = Number(before.totalAllTime ?? 0);
  const afterTotal = Number(after.totalAllTime ?? 0);
  const delta = afterTotal - beforeTotal;

  // Only the Admin SDK (this function, reverting a prior cheat) ever moves
  // totalAllTime backwards — ordinary client writes can't, per
  // firestore.rules. Nothing to check on a decrease.
  if (delta <= 0) return;

  const beforeUpdatedAt = before.updatedAt?.toMillis?.() ?? null;
  const afterUpdatedAt = after.updatedAt?.toMillis?.() ?? Date.now();
  const elapsedMs = beforeUpdatedAt != null ? Math.max(0, afterUpdatedAt - beforeUpdatedAt) : 0;
  const allowance = Math.max(MIN_ALLOWANCE, (elapsedMs / 1000) * MAX_DHIKR_PER_SECOND);

  if (delta <= allowance) return; // plausible given the time elapsed

  const uid = event.params.uid;
  logger.warn('Reverting implausible profile write', {
    uid,
    beforeTotal,
    afterTotal,
    delta,
    elapsedMs,
    allowance: Math.round(allowance),
  });

  // Revert just the counters (not displayName/updatedAt) to what they were
  // before this write, rather than deleting the whole document.
  await db.collection('profiles').doc(uid).set(
    {
      totalAllTime: beforeTotal,
      weekTotal: Math.min(Number(before.weekTotal ?? 0), beforeTotal),
      currentStreak: Number(before.currentStreak ?? 0),
    },
    {merge: true},
  );

  await db.collection('profileAbuseLog').add({
    uid,
    beforeTotal,
    afterTotal,
    delta,
    elapsedMs,
    allowance: Math.round(allowance),
    detectedAt: admin.firestore.FieldValue.serverTimestamp(),
  });
});
