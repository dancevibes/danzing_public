const crypto = require("crypto");
const FOLLOW_UP_MS = 23.5 * 60 * 60 * 1000;

function stableDocumentId(value) {
  return crypto.createHash("sha256").update(value).digest("hex");
}

function followUpJobOptions(options, now = new Date()) {
  if (!options.followUp) return null;
  return {
    ...options,
    dedupeKey: `${options.dedupeKey}:follow-up`,
    scheduledAt: new Date(now.getTime() + FOLLOW_UP_MS),
    followUp: false,
  };
}

function partsAt(date, timeZone) {
  const parts = new Intl.DateTimeFormat("en-US", {
    timeZone,
    year: "numeric",
    month: "2-digit",
    day: "2-digit",
    hour: "2-digit",
    minute: "2-digit",
    second: "2-digit",
    hourCycle: "h23",
  }).formatToParts(date);
  const result = {};
  for (const part of parts) {
    if (part.type !== "literal") result[part.type] = Number(part.value);
  }
  return result;
}

function localPartsToDate(parts, timeZone) {
  const requested = Date.UTC(
    parts.year,
    parts.month - 1,
    parts.day,
    parts.hour,
    parts.minute,
    parts.second || 0,
  );

  for (let gapMinutes = 0; gapMinutes <= 180; gapMinutes += 1) {
    const desired = requested + gapMinutes * 60 * 1000;
    let candidate = desired;
    for (let attempt = 0; attempt < 5; attempt += 1) {
      const actual = partsAt(new Date(candidate), timeZone);
      const actualAsUtc = Date.UTC(
        actual.year,
        actual.month - 1,
        actual.day,
        actual.hour,
        actual.minute,
        actual.second,
      );
      const difference = desired - actualAsUtc;
      if (difference === 0) return new Date(candidate);
      candidate += difference;
    }
  }

  throw new RangeError(`Unable to resolve local time in ${timeZone}.`);
}

function subtractCalendarMonths(parts, months) {
  const monthIndex = parts.year * 12 + parts.month - 1 - months;
  const year = Math.floor(monthIndex / 12);
  const month = monthIndex - year * 12 + 1;
  const lastDay = new Date(Date.UTC(year, month, 0)).getUTCDate();
  return { ...parts, year, month, day: Math.min(parts.day, lastDay) };
}

function scheduledTimeForOffset(start, offset, timeZone) {
  const startDate = new Date(start);
  if (Number.isNaN(startDate.getTime())) {
    throw new TypeError("Event start must be a valid timestamp.");
  }
  if (offset === "start") return startDate;
  if (!["month", "week", "day", "hour"].includes(offset)) {
    throw new TypeError(`Unsupported reminder offset: ${offset}`);
  }

  const local = partsAt(startDate, timeZone);
  if (offset === "hour") {
    return new Date(startDate.getTime() - 60 * 60 * 1000);
  }

  const localDate = new Date(
    Date.UTC(local.year, local.month - 1, local.day),
  );
  if (offset === "month") {
    return localPartsToDate(subtractCalendarMonths(local, 1), timeZone);
  }
  localDate.setUTCDate(localDate.getUTCDate() - (offset === "week" ? 7 : 1));
  return localPartsToDate(
    {
      ...local,
      year: localDate.getUTCFullYear(),
      month: localDate.getUTCMonth() + 1,
      day: localDate.getUTCDate(),
    },
    timeZone,
  );
}

function countdownLabel(offset) {
  return {
    month: "one month",
    week: "one week",
    day: "one day",
    hour: "one hour",
    start: "now",
  }[offset];
}

function hasRelevantEventChange(before, after) {
  return ["start", "location"].some(
    (field) => timestampValue(before[field]) !== timestampValue(after[field]),
  );
}

function timestampValue(value) {
  if (value && typeof value.toMillis === "function") return value.toMillis();
  if (value instanceof Date) return value.getTime();
  return value == null ? null : value;
}

module.exports = {
  countdownLabel,
  followUpJobOptions,
  hasRelevantEventChange,
  scheduledTimeForOffset,
  stableDocumentId,
};
