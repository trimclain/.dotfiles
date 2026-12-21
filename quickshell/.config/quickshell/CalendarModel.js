/*
System Requirements:
  - JavaScript runtime provided by Qt QML (qt6-declarative)
*/

// Civil-date arithmetic uses UTC so DST cannot skip or repeat grid cells.
function civilDate(year, month, day) {
    const date = new Date(0);
    date.setUTCFullYear(year, month, day);
    date.setUTCHours(0, 0, 0, 0);
    return date;
}

function dayNumber(date) {
    return civilDate(date.getFullYear(), date.getMonth(), date.getDate()).getTime() / 86400000;
}

// setFullYear avoids the Date constructor's special handling of years 0–99.
function localDate(date) {
    const local = new Date(0);
    local.setHours(12, 0, 0, 0);
    local.setFullYear(date.getUTCFullYear(), date.getUTCMonth(), date.getUTCDate());
    return local;
}

function sameDay(a, b) {
    return dayNumber(a) === dayNumber(b);
}

function isoWeek(date) {
    const thursday = civilDate(date.getFullYear(), date.getMonth(), date.getDate());
    thursday.setUTCDate(thursday.getUTCDate() + 4 - (thursday.getUTCDay() || 7));
    return Math.ceil(((thursday - civilDate(thursday.getUTCFullYear(), 0, 1)) / 86400000 + 1) / 7);
}

function monthCells(year, month, firstDay) {
    const offset = (civilDate(year, month, 1).getUTCDay() - firstDay + 7) % 7;
    const cells = [];
    for (let i = 0; i < 42; ++i) {
        const date = civilDate(year, month, i - offset + 1);
        cells.push(localDate(date));
    }
    return cells;
}

// Clamp the selected day when stepping from e.g. January 31 to February.
function shiftMonth(date, delta) {
    const last = civilDate(date.getFullYear(), date.getMonth() + delta + 1, 0);
    last.setUTCDate(Math.min(date.getDate(), last.getUTCDate()));
    return localDate(last);
}

function yearProgress(date) {
    const start = civilDate(date.getFullYear(), 0, 1).getTime() / 86400000;
    const end = civilDate(date.getFullYear() + 1, 0, 1).getTime() / 86400000;
    return { day: dayNumber(date) - start + 1, total: end - start, fraction: (dayNumber(date) - start) / (end - start) };
}
