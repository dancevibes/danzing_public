const test = require("node:test");
const assert = require("node:assert/strict");
const {
  hasRelevantEventChange,
  followUpJobOptions,
  scheduledTimeForOffset,
  stableDocumentId,
} = require("./notification_helpers");

test("calendar reminders preserve the local wall-clock time across DST", () => {
  const start = new Date("2024-03-10T13:00:00.000Z");
  const weekBefore = scheduledTimeForOffset(
    start,
    "week",
    "America/New_York",
  );

  assert.equal(weekBefore.toISOString(), "2024-03-03T14:00:00.000Z");
});

test("month reminders clamp to the final day of the previous month", () => {
  const start = new Date("2024-03-31T13:30:00.000Z");
  const monthBefore = scheduledTimeForOffset(
    start,
    "month",
    "America/New_York",
  );

  assert.equal(monthBefore.toISOString(), "2024-02-29T14:30:00.000Z");
});

test("hour reminders are absolute and stable job IDs are deterministic", () => {
  const start = new Date("2024-03-10T13:00:00.000Z");

  assert.equal(
    scheduledTimeForOffset(start, "hour", "America/New_York").toISOString(),
    "2024-03-10T12:00:00.000Z",
  );
  assert.equal(stableDocumentId("CAL2:event:day"), stableDocumentId("CAL2:event:day"));
  assert.notEqual(stableDocumentId("CAL2:event:day"), stableDocumentId("CAL2:event:week"));
});

test("At Start reminders use the event start instant", () => {
  const start = new Date("2025-01-01T10:30:00.000Z");
  assert.equal(
    scheduledTimeForOffset(start, "start", "America/New_York").getTime(),
    start.getTime(),
  );
});

test("only event time and location changes trigger CAL1 event updates", () => {
  const before = {
    start: { toMillis: () => 1 },
    location: "Studio A",
    notes: "Before",
  };
  const boardOnlyChange = { ...before, notes: "After" };
  const locationChange = { ...before, location: "Studio B" };

  assert.equal(hasRelevantEventChange(before, boardOnlyChange), false);
  assert.equal(hasRelevantEventChange(before, locationChange), true);
});

test("FIL0, COR0, and COR3 create one non-recurring 23.5-hour follow-up", () => {
  const triggeredAt = new Date("2025-01-01T00:00:00.000Z");
  const delayMs = 23.5 * 60 * 60 * 1000;

  for (const notificationId of ["FIL0", "COR0", "COR3"]) {
    const immediate = {
      dedupeKey: `${notificationId}:source`,
      notificationId,
      followUp: true,
    };
    const followUp = followUpJobOptions(immediate, triggeredAt);

    assert.equal(followUp.notificationId, notificationId);
    assert.equal(followUp.scheduledAt.getTime() - triggeredAt.getTime(), delayMs);
    assert.equal(followUp.dedupeKey, `${immediate.dedupeKey}:follow-up`);
    assert.equal(followUp.followUp, false);
    assert.equal(followUpJobOptions(followUp, triggeredAt), null);
  }
});
