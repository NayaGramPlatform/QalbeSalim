/**
 * Qalbe Salim v3.4.32 QS — Pure JavaScript Offline Core Engine
 * Package: org.nayagram.qalbesalim (100% Offline, Zero Servers, Zero Tracking)
 *
 * Includes:
 * 1. Offline Astronomical Prayer Time Calculator (Solar Declination + Equation of Time)
 * 2. Offline Great-Circle Spherical Qibla Bearing Math
 * 3. Offline Vault JSON Backup & Restore Validation
 */

export const QALBE_META = Object.freeze({
  appName: 'Qalbe Salim',
  appNameBn: 'ক্বালবে সালীম',
  taglineBn: 'প্রশান্ত হৃদয়ের সঙ্গী',
  version: 'v3.4.32 QS',
  fullVersionLabel: 'Qalbe Salim v3.4.32 QS',
  packageId: 'org.nayagram.qalbesalim',
  license: 'GNU GPL-3.0',
});

const DEG2RAD = Math.PI / 180;
const RAD2DEG = 180 / Math.PI;
const KAABA_LAT = 21.422487;
const KAABA_LON = 39.826206;

function fixAngle(a) {
  let v = a - 360 * Math.floor(a / 360);
  return v < 0 ? v + 360 : v;
}

function fixHour(h) {
  let v = h - 24 * Math.floor(h / 24);
  return v < 0 ? v + 24 : v;
}

function formatHour24(decimalHour) {
  const h = fixHour(decimalHour + 0.5 / 60);
  const hh = Math.floor(h);
  const mm = Math.floor((h - hh) * 60);
  return `${String(hh).padStart(2, '0')}:${String(mm).padStart(2, '0')}`;
}

export function computeQiblaBearing(latDeg, lonDeg) {
  const phi1 = latDeg * DEG2RAD;
  const phi2 = KAABA_LAT * DEG2RAD;
  const dLambda = (KAABA_LON - lonDeg) * DEG2RAD;
  const y = Math.sin(dLambda);
  const x = Math.cos(phi1) * Math.tan(phi2) - Math.sin(phi1) * Math.cos(dLambda);
  return fixAngle(Math.atan2(y, x) * RAD2DEG);
}

export function computeAstronomicalPrayers(lat, lon, tzOffsetHours = 6, date = new Date()) {
  const y = date.getFullYear();
  const m = date.getMonth() + 1;
  const d = date.getDate();
  const a = Math.floor((14 - m) / 12);
  const y2 = y + 4800 - a;
  const m2 = m + 12 * a - 3;
  const jd =
    d + Math.floor((153 * m2 + 2) / 5) + 365 * y2 + Math.floor(y2 / 4) -
    Math.floor(y2 / 100) + Math.floor(y2 / 400) - 32045 - lon / 360;

  const D = jd - 2451545.0;
  const g = fixAngle(357.529 + 0.98560028 * D);
  const q = fixAngle(280.459 + 0.98564736 * D);
  const L = fixAngle(q + 1.915 * Math.sin(g * DEG2RAD) + 0.02 * Math.sin(2 * g * DEG2RAD));
  const e = 23.439 - 0.00000036 * D;
  const ra = (Math.atan2(Math.cos(e * DEG2RAD) * Math.sin(L * DEG2RAD), Math.cos(L * DEG2RAD)) * RAD2DEG) / 15;
  const decl = Math.asin(Math.sin(e * DEG2RAD) * Math.sin(L * DEG2RAD)) * RAD2DEG;
  const eqTime = q / 15 - fixHour(ra);
  const dhuhr = 12 + tzOffsetHours - lon / 15 - eqTime;

  const hourAngleForAlt = (altDeg) => {
    const cosH =
      (Math.sin(altDeg * DEG2RAD) - Math.sin(lat * DEG2RAD) * Math.sin(decl * DEG2RAD)) /
      (Math.cos(lat * DEG2RAD) * Math.cos(decl * DEG2RAD));
    return (Math.acos(Math.max(-1, Math.min(1, cosH))) * RAD2DEG) / 15;
  };

  const asrAlt = Math.atan(1 / (2 + Math.tan(Math.abs(lat - decl) * DEG2RAD))) * RAD2DEG;
  return {
    fajr: formatHour24(dhuhr - hourAngleForAlt(-18)),
    dhuhr: formatHour24(dhuhr + 2 / 60),
    asr: formatHour24(dhuhr + hourAngleForAlt(asrAlt)),
    maghrib: formatHour24(dhuhr + hourAngleForAlt(-0.833) + 2 / 60),
    isha: formatHour24(dhuhr + hourAngleForAlt(-18)),
  };
}
