import React, { useEffect, useState } from 'react';
import {
  BookOpen,
  Check,
  ChevronRight,
  CloudSun,
  Compass,
  Copy,
  Flame,
  HeartHandshake,
  HelpCircle,
  Landmark,
  Moon,
  MoonStar,
  RotateCcw,
  Scroll,
  ShieldCheck,
  Sun,
  Sunrise,
  Sunset,
  Users,
} from 'lucide-react';
import {
  ISLAMIC_KNOWLEDGE_ARTICLES,
  KnowledgeCategory,
} from '../data/islamicKnowledgeLibrary';
import { AKHIRAH_CHAPTERS } from '../data/akhirahChapters';
import { CORE_AYAT, QURAN_AYATS } from '../data/quranLibrary';
import { SAHIH_HADITHS } from '../data/hadithDuaLibrary';
import { getUiText } from '../data/qalbeLanguages';
import { computeHijriDateBn } from '../engine/qalbeJsEngine';
import { playClickSound } from '../engine/soundEngine';
import { loadKnowledgeProgress } from '../storage/knowledgeProgress';
import {
  emptyNamazLog,
  getTodayKey,
  NamazKey,
  QalbeVaultState,
  toBnDigits,
  triggerHaptic,
} from '../storage/localVault';

const NAMAZ_ITEMS: {
  key: NamazKey;
  labelBn: string;
  icon: React.ComponentType<{ className?: string }>;
}[] = [
  { key: 'fajr', labelBn: 'ফজর', icon: Sunrise },
  { key: 'dhuhr', labelBn: 'যোহর', icon: Sun },
  { key: 'asr', labelBn: 'আসর', icon: CloudSun },
  { key: 'maghrib', labelBn: 'মাগরিব', icon: Sunset },
  { key: 'isha', labelBn: 'এশা', icon: Moon },
];

function computeNextPrayer(now: Date, times: Record<NamazKey, string>) {
  for (const item of NAMAZ_ITEMS) {
    const [hh, mm] = (times[item.key] || '05:00').split(':').map(Number);
    const target = new Date(
      now.getFullYear(),
      now.getMonth(),
      now.getDate(),
      hh || 0,
      mm || 0,
      0
    );
    if (target.getTime() > now.getTime()) {
      return {
        labelBn: item.labelBn,
        timeStr: times[item.key],
        diffSec: Math.floor((target.getTime() - now.getTime()) / 1000),
      };
    }
  }
  const [fH, fM] = (times.fajr || '04:45').split(':').map(Number);
  const tomorrow = new Date(
    now.getFullYear(),
    now.getMonth(),
    now.getDate() + 1,
    fH || 4,
    fM || 45,
    0
  );
  return {
    labelBn: 'ফজর',
    timeStr: times.fajr,
    diffSec: Math.floor((tomorrow.getTime() - now.getTime()) / 1000),
  };
}

export interface HomeViewProps {
  langCode: string;
  vault: QalbeVaultState;
  onOpenTaqwaShield: () => void;
  onOpenQibla: () => void;
  onToggleNamaz: (key: NamazKey) => void;
  onNightlyCheckIn: (status: 'won' | 'trying') => void;
  onResetStreak: () => void;
  onNavigateTab: (
    tab: 'home' | 'library' | 'knowledge' | 'family' | 'namaz' | 'diary' | 'akhirah'
  ) => void;
  onOpenKnowledgeCategory: (cat: KnowledgeCategory | 'all', articleId?: string) => void;
}

export const HomeView: React.FC<HomeViewProps> = ({
  langCode,
  vault,
  onOpenTaqwaShield,
  onOpenQibla,
  onToggleNamaz,
  onNightlyCheckIn,
  onResetStreak,
  onNavigateTab,
  onOpenKnowledgeCategory,
}) => {
  const [nowMs, setNowMs] = useState(() => Date.now());
  const [confirmReset, setConfirmReset] = useState(false);
  const [copiedId, setCopiedId] = useState<string | null>(null);
  const [knowledgeProgress, setKnowledgeProgress] = useState(() => loadKnowledgeProgress());

  useEffect(() => {
    const id = window.setInterval(() => setNowMs(Date.now()), 1000);
    return () => window.clearInterval(id);
  }, []);

  useEffect(() => {
    setKnowledgeProgress(loadKnowledgeProgress());
  }, [vault]);

  const nowDate = new Date(nowMs);
  const nextPrayer = computeNextPrayer(nowDate, vault.reminders.times);
  const npH = Math.floor(nextPrayer.diffSec / 3600);
  const npM = Math.floor((nextPrayer.diffSec % 3600) / 60);
  const npS = nextPrayer.diffSec % 60;

  const elapsedSec = Math.max(0, Math.floor((nowMs - vault.streakStartMs) / 1000));
  const days = Math.floor(elapsedSec / 86400);
  const hours = Math.floor((elapsedSec % 86400) / 3600);
  const minutes = Math.floor((elapsedSec % 3600) / 60);
  const seconds = elapsedSec % 60;

  const todayKey = getTodayKey();
  const todayNamaz = vault.namazByDate[todayKey] || emptyNamazLog();
  const completedNamazCount = NAMAZ_ITEMS.filter((n) => todayNamaz[n.key]).length;
  const todayCheckIn = vault.nightlyCheckIns[todayKey];

  const dayOfYear = Math.floor(nowMs / 86400000);
  const dailyAyat = QURAN_AYATS[dayOfYear % QURAN_AYATS.length];
  const dailyHadith = SAHIH_HADITHS[dayOfYear % SAHIH_HADITHS.length];
  const featuredLesson =
    ISLAMIC_KNOWLEDGE_ARTICLES[dayOfYear % ISLAMIC_KNOWLEDGE_ARTICLES.length];

  const totalItems = ISLAMIC_KNOWLEDGE_ARTICLES.length + AKHIRAH_CHAPTERS.length;
  const totalCompleted =
    knowledgeProgress.readArticleIds.length + knowledgeProgress.readAkhirahIds.length;
  const overallProgressPct = Math.round((totalCompleted / Math.max(1, totalItems)) * 100);

  const handleCopy = (id: string, text: string) => {
    triggerHaptic(20);
    playClickSound('click');
    try {
      void navigator.clipboard.writeText(text);
    } catch {
      // Clipboard unavailable
    }
    setCopiedId(id);
    window.setTimeout(() => setCopiedId(null), 1800);
  };

  return (
    <div className="space-y-6">
      {/* Bright, high-contrast Live Next Prayer Countdown Strip */}
      <section className="qs-prayer-banner flex flex-wrap items-center justify-between gap-4 rounded-2xl px-5 py-4">
        <div className="flex items-center gap-3.5">
          <div className="flex h-11 w-11 shrink-0 items-center justify-center rounded-xl bg-gradient-to-br from-[#0284C7] to-[#059669] text-white shadow-sm">
            <MoonStar className="h-5 w-5" />
          </div>
          <div>
            <p className="text-sm font-bold leading-snug text-[#0B2545] dark:text-white">
              {getUiText(langCode, 'nextPrayer')}: {nextPrayer.labelBn} ({toBnDigits(nextPrayer.timeStr)})
            </p>
            <p className="text-xs font-medium text-[#355673] dark:text-[#BAE6FD]">
              {computeHijriDateBn(nowDate)} · সম্পূর্ণ অফলাইন ও বিজ্ঞাপনমুক্ত
            </p>
          </div>
        </div>

        <div className="flex items-center gap-3">
          <div className="rounded-xl border border-[#BBDDF2] bg-white px-3.5 py-2 font-display text-sm font-bold tracking-wide tabular-nums text-[#047857] dark:border-[#1E4E78] dark:bg-[#062038] dark:text-cyan-200">
            {toBnDigits(String(npH).padStart(2, '0'))}:{toBnDigits(String(npM).padStart(2, '0'))}:
            {toBnDigits(String(npS).padStart(2, '0'))}
          </div>
          <button
            type="button"
            onClick={() => {
              triggerHaptic(25);
              onOpenQibla();
            }}
            className="inline-flex min-h-[40px] cursor-pointer items-center gap-1.5 rounded-xl bg-[#0284C7] px-4 py-2 text-xs font-bold text-white shadow-sm transition-colors hover:bg-[#0369A1] active:scale-[0.98]"
          >
            <Compass className="h-4 w-4" />
            {getUiText(langCode, 'qiblaCompass')}
          </button>
        </div>
      </section>

      {/* Top Row: Bright Serene Flagship Hero + Today's Islamic Lesson & Self-Purification */}
      <section className="grid grid-cols-1 gap-6 lg:grid-cols-12 lg:items-stretch">
        <div className="qs-hero-gradient relative overflow-hidden rounded-3xl p-6 sm:p-8 lg:col-span-7">
          {/* Subtle animated geometric Rub el Hizb ornament */}
          <svg
            aria-hidden="true"
            viewBox="0 0 260 260"
            className="qs-star-rotate pointer-events-none absolute -right-12 -top-12 h-60 w-60 text-[#0284C7]/12 dark:text-cyan-200/12"
            fill="none"
            stroke="currentColor"
            strokeWidth="1.4"
          >
            <rect x="64" y="64" width="132" height="132" />
            <rect x="64" y="64" width="132" height="132" transform="rotate(45 130 130)" />
            <circle cx="130" cy="130" r="96" />
          </svg>

          <div className="relative z-10 flex flex-col justify-between gap-6 lg:h-full">
            <div>
              <div className="flex items-center gap-3.5">
                <div className="flex h-13 w-13 shrink-0 items-center justify-center overflow-hidden rounded-full border border-[#BBDDF2] bg-white shadow-sm dark:border-cyan-400/40">
                  <img
                    src="/pwa-512x512.png"
                    alt="Qalbe Salim"
                    className="h-full w-full rounded-full object-cover"
                  />
                </div>
                <div>
                  <p className="text-xs font-bold text-[#0369A1] dark:text-cyan-300">
                    {CORE_AYAT.surah}
                  </p>
                  <p className="text-base font-bold text-[#0B2545] dark:text-white">
                    {getUiText(langCode, 'brand')} · {getUiText(langCode, 'tagline')}
                  </p>
                </div>
              </div>

              <p className="font-arabic mt-5 text-right text-3xl leading-[2.15] text-[#064E3B] dark:text-white sm:text-4xl">
                {CORE_AYAT.arabic}
              </p>
              <p className="mt-2 text-sm font-semibold text-[#0F5D75] dark:text-cyan-200">
                “{CORE_AYAT.pronunciation}”
              </p>
              <p className="mt-1.5 max-w-2xl text-base leading-relaxed text-[#1E3B56] dark:text-[#E2F0FB]">
                {CORE_AYAT.meaningBn}
              </p>
            </div>

            {/* Clean Primary Action Button: Taqwa Shield */}
            <div className="border-t border-[#CBE2F2] pt-5 dark:border-white/15">
              <button
                type="button"
                onClick={onOpenTaqwaShield}
                className="group flex min-h-[72px] w-full cursor-pointer items-center justify-between gap-4 rounded-2xl border border-[#A7DFCB] bg-white px-5 py-4 text-left shadow-sm transition-all duration-150 hover:border-[#059669] hover:bg-[#F7FFFC] active:scale-[0.985] dark:border-emerald-700/60 dark:bg-[#081A30] dark:hover:bg-[#0D2542]"
              >
                <div className="flex items-center gap-4">
                  <div className="flex h-12 w-12 shrink-0 items-center justify-center rounded-2xl bg-gradient-to-br from-[#059669] to-[#0284C7] text-white shadow-sm">
                    <ShieldCheck className="h-6 w-6" />
                  </div>
                  <div>
                    <span className="block text-lg font-bold leading-snug text-[#0B2545] dark:text-white">
                      আত্মশুদ্ধি ও তাকওয়া ঢাল
                    </span>
                    <span className="mt-0.5 block text-xs font-medium text-[#3F5E7A] dark:text-[#B9D3EB]">
                      তাড়না এলে চাপুন · শ্বাস-প্রশ্বাস, কুরআনের আয়াত ও আখিরাত স্মরণ
                    </span>
                  </div>
                </div>
                <ChevronRight className="h-5 w-5 shrink-0 text-[#0284C7] transition-transform group-hover:translate-x-0.5 dark:text-cyan-300" />
              </button>
            </div>
          </div>
        </div>

        {/* 1. Today's Islamic Lesson & 10. Personal Knowledge Progress */}
        <div className="qs-surface flex flex-col justify-between p-6 lg:col-span-5">
          <div>
            <p className="text-xs font-bold text-[#047857] dark:text-emerald-300">
              {getUiText(langCode, 'todaysLesson')} · {featuredLesson.categoryLabelBn}
            </p>
            <h2 className="mt-2 text-lg font-bold leading-snug text-[#0B2545] dark:text-white">
              {featuredLesson.titleBn}
            </h2>
            <p className="mt-2 text-sm leading-relaxed text-[#385874] dark:text-[#C4DCF2]">
              {featuredLesson.introductionBn.slice(0, 175)}...
            </p>
            <button
              type="button"
              onClick={() => onOpenKnowledgeCategory(featuredLesson.category, featuredLesson.id)}
              className="mt-4 inline-flex min-h-[40px] cursor-pointer items-center gap-1.5 text-sm font-bold text-[#0369A1] hover:underline dark:text-cyan-300"
            >
              <BookOpen className="h-4 w-4" />
              বিস্তারিত আলোচনা পড়ুন ({toBnDigits(featuredLesson.readMinutes)} মিনিট)
            </button>
          </div>

          {/* 10. Personal Knowledge Progress */}
          <div className="mt-6 border-t border-[#DCEBF6] pt-5 dark:border-[#1E3F66]">
            <div className="flex items-center justify-between gap-2">
              <span className="text-sm font-bold text-[#0B2545] dark:text-white">
                {getUiText(langCode, 'knowledgeProgress')}
              </span>
              <span className="font-display tabular-nums text-sm font-bold text-[#047857] dark:text-emerald-300">
                {toBnDigits(overallProgressPct)}%
              </span>
            </div>
            <div className="mt-2 h-2.5 w-full overflow-hidden rounded-full bg-[#DCEBF6] dark:bg-[#143052]">
              <div
                className="h-full rounded-full bg-gradient-to-r from-[#0284C7] to-[#059669] transition-all duration-300"
                style={{ width: `${Math.max(4, overallProgressPct)}%` }}
              />
            </div>
            <div className="mt-3 grid grid-cols-3 gap-2 text-center">
              <div className="rounded-xl border border-[#DCEBF6] bg-[#F5FAFF] px-2 py-2 dark:border-[#1D3E63] dark:bg-[#081A30]">
                <p className="font-display tabular-nums text-base font-bold text-[#0369A1] dark:text-cyan-300">
                  {toBnDigits(knowledgeProgress.readArticleIds.length)}/
                  {toBnDigits(ISLAMIC_KNOWLEDGE_ARTICLES.length)}
                </p>
                <p className="text-[11px] font-medium text-[#476582] dark:text-[#9CBAD6]">
                  পঠিত প্রবন্ধ
                </p>
              </div>
              <div className="rounded-xl border border-[#DCEBF6] bg-[#F5FAFF] px-2 py-2 dark:border-[#1D3E63] dark:bg-[#081A30]">
                <p className="font-display tabular-nums text-base font-bold text-[#047857] dark:text-emerald-300">
                  {toBnDigits(knowledgeProgress.readAkhirahIds.length)}/
                  {toBnDigits(AKHIRAH_CHAPTERS.length)}
                </p>
                <p className="text-[11px] font-medium text-[#476582] dark:text-[#9CBAD6]">
                  আখিরাত অধ্যায়
                </p>
              </div>
              <div className="rounded-xl border border-[#DCEBF6] bg-[#F5FAFF] px-2 py-2 dark:border-[#1D3E63] dark:bg-[#081A30]">
                <p className="font-display tabular-nums text-base font-bold text-[#0B2545] dark:text-white">
                  {toBnDigits(completedNamazCount)}/{toBnDigits(5)}
                </p>
                <p className="text-[11px] font-medium text-[#476582] dark:text-[#9CBAD6]">
                  আজকের নামাজ
                </p>
              </div>
            </div>
          </div>
        </div>
      </section>

      {/* 3, 4, 5, 8. Core Islamic Knowledge Pillars Grid */}
      <section aria-label="ইসলামিক জ্ঞান বিভাগসমূহ" className="grid grid-cols-1 gap-4 sm:grid-cols-2 lg:grid-cols-4">
        {[
          {
            cat: 'prophets' as KnowledgeCategory,
            title: 'নবী-রাসূলদের ইতিহাস',
            desc: 'ইবরাহীম (আ.), ইউসুফ (আ.) ও অন্যান্য নবীদের বিস্তারিত ঘটনা ও শিক্ষা',
            icon: BookOpen,
            accent: 'text-[#047857] bg-[#ECFDF5] dark:bg-emerald-950/60 dark:text-emerald-300',
          },
          {
            cat: 'sahaba' as KnowledgeCategory,
            title: 'সাহাবিদের জীবন ও আদর্শ',
            desc: 'ন্যায়বিচার, সত্যনিষ্ঠা ও ত্যাগের নির্ভরযোগ্য ঐতিহাসিক উদাহরণ',
            icon: Users,
            accent: 'text-[#0369A1] bg-[#E0F2FE] dark:bg-sky-950/60 dark:text-sky-300',
          },
          {
            cat: 'history' as KnowledgeCategory,
            title: 'ইসলামিক ইতিহাস ও সভ্যতা',
            desc: 'বায়তুল হিকমাহ ও জ্ঞানবিজ্ঞানে মুসলিম সভ্যতার অবদান',
            icon: Landmark,
            accent: 'text-[#0E7490] bg-[#CFFAFE] dark:bg-cyan-950/60 dark:text-cyan-300',
          },
          {
            cat: 'qa' as KnowledgeCategory,
            title: 'ইসলামিক প্রশ্নোত্তর',
            desc: 'সহিহ দলিল, মতভেদের স্বচ্ছতা ও যোগ্য আলেমের পরামর্শের নির্দেশনা',
            icon: HelpCircle,
            accent: 'text-[#0F766E] bg-[#CCFBF1] dark:bg-teal-950/60 dark:text-teal-300',
          },
        ].map((item) => {
          const Icon = item.icon;
          return (
            <button
              key={item.cat}
              type="button"
              onClick={() => onOpenKnowledgeCategory(item.cat)}
              className="qs-surface group flex min-h-[118px] cursor-pointer flex-col justify-between p-5 text-left transition-all duration-150 hover:border-[#0284C7]/60 active:scale-[0.985]"
            >
              <div className="flex items-start gap-3">
                <div
                  className={`flex h-10 w-10 shrink-0 items-center justify-center rounded-xl ${item.accent}`}
                >
                  <Icon className="h-5 w-5" />
                </div>
                <div>
                  <h3 className="text-sm font-bold leading-snug text-[#0B2545] dark:text-white">
                    {item.title}
                  </h3>
                  <p className="mt-1 text-xs leading-relaxed text-[#476582] dark:text-[#A9C4DE]">
                    {item.desc}
                  </p>
                </div>
              </div>
              <span className="mt-3 inline-flex items-center gap-1 text-xs font-bold text-[#0369A1] group-hover:underline dark:text-cyan-300">
                পড়ুন
                <ChevronRight className="h-3.5 w-3.5" />
              </span>
            </button>
          );
        })}
      </section>

      {/* 2. Daily Qur'an & Sahih Hadith */}
      <section className="space-y-4">
        <div className="flex flex-wrap items-center justify-between gap-2">
          <h2 className="text-lg font-bold text-[#0B2545] dark:text-white">
            {getUiText(langCode, 'dailyQuranHadith')}
          </h2>
          <button
            type="button"
            onClick={() => onNavigateTab('library')}
            className="cursor-pointer text-sm font-bold text-[#0369A1] hover:underline dark:text-cyan-300"
          >
            সম্পূর্ণ কুরআন ও ৯৯ নাম দেখুন
          </button>
        </div>

        <div className="grid grid-cols-1 gap-5 lg:grid-cols-2">
          <article className="qs-surface p-6">
            <div className="flex items-center justify-between gap-2 text-xs font-semibold text-[#047857] dark:text-emerald-300">
              <span>দৈনিক তাদাব্বুর আয়াত · {dailyAyat.surah}</span>
              <button
                type="button"
                onClick={() =>
                  handleCopy(
                    'ayat',
                    `${dailyAyat.arabic}\n${dailyAyat.meaningBn} (${dailyAyat.surah})`
                  )
                }
                className="inline-flex cursor-pointer items-center gap-1 font-bold text-[#0369A1] hover:underline dark:text-cyan-300"
              >
                <Copy className="h-3.5 w-3.5" />
                {copiedId === 'ayat' ? 'কপি হয়েছে' : 'কপি'}
              </button>
            </div>
            <p className="font-arabic mt-3 text-right text-2xl leading-[2.15] text-[#064E3B] dark:text-emerald-100">
              {dailyAyat.arabic}
            </p>
            <p className="mt-2 text-xs font-semibold text-[#0F5D75] dark:text-cyan-300">
              {dailyAyat.pronunciation}
            </p>
            <p className="mt-1.5 text-sm leading-relaxed text-[#0B2545] dark:text-[#EDF5FC]">
              {dailyAyat.meaningBn}
            </p>
            <p className="mt-3 border-t border-[#E1EEF7] pt-3 text-sm leading-relaxed text-[#3D5B78] dark:border-[#1E3F66] dark:text-[#B9D3EB]">
              {dailyAyat.lessonBn}
            </p>
          </article>

          <article className="qs-surface p-6">
            <div className="flex items-center justify-between gap-2 text-xs font-semibold text-[#0369A1] dark:text-sky-300">
              <span>দৈনিক সহিহ হাদিস · {dailyHadith.source}</span>
              <button
                type="button"
                onClick={() =>
                  handleCopy(
                    'hadith',
                    `${dailyHadith.arabic}\n${dailyHadith.textBn} (${dailyHadith.source})`
                  )
                }
                className="inline-flex cursor-pointer items-center gap-1 font-bold text-[#0369A1] hover:underline dark:text-cyan-300"
              >
                <Copy className="h-3.5 w-3.5" />
                {copiedId === 'hadith' ? 'কপি হয়েছে' : 'কপি'}
              </button>
            </div>
            <h3 className="mt-2 text-base font-bold text-[#0B2545] dark:text-white">
              {dailyHadith.titleBn}
            </h3>
            <p className="font-arabic mt-3 text-right text-xl leading-[2.1] text-[#0B3B61] dark:text-sky-100">
              {dailyHadith.arabic}
            </p>
            <p className="mt-2 text-sm leading-relaxed text-[#1A3550] dark:text-[#DCEBFA]">
              {dailyHadith.textBn}
            </p>
          </article>
        </div>
      </section>

      {/* 7. Daily Worship & 5-Waqt Prayer Strip + 6. Self-Purification Tracker */}
      <section className="grid grid-cols-1 gap-6 lg:grid-cols-12">
        <div className="qs-surface p-6 lg:col-span-7">
          <div className="flex flex-wrap items-center justify-between gap-2">
            <div>
              <h2 className="text-lg font-bold text-[#0B2545] dark:text-white">
                দৈনিক আমল ও ৫ ওয়াক্ত নামাজ
              </h2>
              <p className="text-xs font-medium text-[#476582] dark:text-[#9CBAD6]">
                আজকে আদায় হয়েছে: {toBnDigits(completedNamazCount)} / ৫ ওয়াক্ত
              </p>
            </div>
            <button
              type="button"
              onClick={() => onNavigateTab('namaz')}
              className="cursor-pointer text-sm font-bold text-[#0369A1] hover:underline dark:text-cyan-300"
            >
              দোয়া ও তাসবিহ খুলুন
            </button>
          </div>

          <div className="mt-4 grid grid-cols-2 gap-3 sm:grid-cols-5">
            {NAMAZ_ITEMS.map((item) => {
              const done = todayNamaz[item.key];
              const Icon = item.icon;
              return (
                <button
                  key={item.key}
                  type="button"
                  onClick={() => {
                    triggerHaptic(35);
                    onToggleNamaz(item.key);
                  }}
                  className={`flex min-h-[82px] cursor-pointer flex-col justify-between rounded-2xl border p-3.5 text-left transition-all active:scale-[0.98] ${
                    done
                      ? 'border-transparent bg-gradient-to-br from-[#059669] to-[#0284C7] text-white shadow-sm'
                      : 'border-[#C7DFF0] bg-[#F5FAFF] text-[#0B2545] hover:border-[#0284C7] dark:border-[#1E4068] dark:bg-[#081A30] dark:text-white'
                  }`}
                >
                  <div className="flex w-full items-center justify-between">
                    <Icon
                      className={`h-4 w-4 ${done ? 'text-white' : 'text-[#0284C7] dark:text-cyan-300'}`}
                    />
                    <span
                      className={`flex h-5 w-5 items-center justify-center rounded-full border ${
                        done
                          ? 'border-white bg-white text-[#047857]'
                          : 'border-[#9FC1DC] dark:border-[#355A82]'
                      }`}
                    >
                      {done && <Check className="h-3 w-3 stroke-[3]" />}
                    </span>
                  </div>
                  <div className="mt-2">
                    <span className="block text-sm font-bold">{item.labelBn}</span>
                    <span
                      className={`block text-[11px] font-medium tabular-nums ${
                        done ? 'text-sky-50' : 'text-[#476582] dark:text-[#9CBAD6]'
                      }`}
                    >
                      {done ? 'আদায় হয়েছে' : toBnDigits(vault.reminders.times[item.key])}
                    </span>
                  </div>
                </button>
              );
            })}
          </div>
        </div>

        {/* 6. Self-Purification & Character Streak */}
        <div className="qs-surface flex flex-col justify-between p-6 lg:col-span-5">
          <div>
            <div className="flex items-center justify-between gap-2">
              <h2 className="flex items-center gap-2 text-base font-bold text-[#0B2545] dark:text-white">
                <Flame className="h-4 w-4 text-[#059669]" />
                আত্মশুদ্ধি ও চরিত্র গঠন
              </h2>
              <button
                type="button"
                onClick={() => onOpenKnowledgeCategory('tazkiyah')}
                className="cursor-pointer text-xs font-bold text-[#0369A1] hover:underline dark:text-cyan-300"
              >
                তাজকিয়া পাঠ
              </button>
            </div>

            <div className="mt-4 grid grid-cols-4 gap-2 text-center">
              {[
                { val: days, label: 'দিন' },
                { val: hours, label: 'ঘণ্টা' },
                { val: minutes, label: 'মিনিট' },
                { val: seconds, label: 'সেকেন্ড' },
              ].map((u) => (
                <div
                  key={u.label}
                  className="rounded-xl border border-[#DCEBF6] bg-[#F5FAFF] px-1.5 py-2.5 dark:border-[#1E4068] dark:bg-[#081A30]"
                >
                  <div className="font-display tabular-nums text-xl font-bold text-[#0B2545] dark:text-cyan-200">
                    {toBnDigits(String(u.val).padStart(2, '0'))}
                  </div>
                  <div className="text-[11px] font-medium text-[#476582] dark:text-[#9CBAD6]">
                    {u.label}
                  </div>
                </div>
              ))}
            </div>
          </div>

          <div className="mt-4 border-t border-[#E1EEF7] pt-3.5 dark:border-[#1E3F66]">
            <div className="grid grid-cols-2 gap-2">
              <button
                type="button"
                onClick={() => {
                  triggerHaptic(30);
                  onNightlyCheckIn('won');
                }}
                className={`min-h-[42px] cursor-pointer rounded-xl px-2.5 text-xs font-bold transition-colors ${
                  todayCheckIn?.status === 'won'
                    ? 'bg-[#059669] text-white'
                    : 'border border-[#C2DCF0] bg-[#F5FAFF] text-[#0B2545] hover:border-[#059669] dark:border-[#1E4068] dark:bg-[#081A30] dark:text-white'
                }`}
              >
                আজ স্থির ছিলাম
              </button>
              <button
                type="button"
                onClick={() => {
                  triggerHaptic(20);
                  onNightlyCheckIn('trying');
                }}
                className={`min-h-[42px] cursor-pointer rounded-xl px-2.5 text-xs font-bold transition-colors ${
                  todayCheckIn?.status === 'trying'
                    ? 'bg-[#0284C7] text-white'
                    : 'border border-[#C2DCF0] bg-[#F5FAFF] text-[#0B2545] hover:border-[#0284C7] dark:border-[#1E4068] dark:bg-[#081A30] dark:text-white'
                }`}
              >
                চেষ্টা করছি
              </button>
            </div>
            <div className="mt-2.5 flex items-center justify-between text-xs text-[#4B6884] dark:text-[#98B5D1]">
              <span>শুধু আপনার ফোনেই সংরক্ষিত</span>
              {!confirmReset ? (
                <button
                  type="button"
                  onClick={() => setConfirmReset(true)}
                  className="inline-flex cursor-pointer items-center gap-1 font-bold text-[#0369A1] hover:underline dark:text-cyan-300"
                >
                  <RotateCcw className="h-3 w-3" />
                  রিসেট
                </button>
              ) : (
                <span className="flex items-center gap-2">
                  <button
                    type="button"
                    onClick={() => {
                      onResetStreak();
                      setConfirmReset(false);
                    }}
                    className="cursor-pointer font-bold text-rose-700 underline dark:text-rose-400"
                  >
                    নিশ্চিত
                  </button>
                  <button
                    type="button"
                    onClick={() => setConfirmReset(false)}
                    className="cursor-pointer text-[#476582] dark:text-[#9CBAD6]"
                  >
                    বাতিল
                  </button>
                </span>
              )}
            </div>
          </div>
        </div>
      </section>

      {/* 9. Akhirah — পরকালের যাত্রা (Bright Serene Banner) */}
      <section className="qs-hero-gradient rounded-3xl p-6 sm:p-7">
        <div className="flex flex-col gap-4 sm:flex-row sm:items-center sm:justify-between">
          <div className="flex items-start gap-4">
            <div className="flex h-12 w-12 shrink-0 items-center justify-center rounded-2xl bg-gradient-to-br from-[#0284C7] to-[#059669] text-white shadow-sm">
              <Scroll className="h-6 w-6" />
            </div>
            <div>
              <p className="text-xs font-bold text-[#047857] dark:text-emerald-300">
                কুরআন ও সহিহ হাদিস ভিত্তিক পরকাল শিক্ষা
              </p>
              <h2 className="mt-0.5 text-lg font-bold text-[#0B2545] dark:text-white sm:text-xl">
                আখিরাত — পরকালের যাত্রা
              </h2>
              <p className="mt-1 max-w-2xl text-sm leading-relaxed text-[#355370] dark:text-[#C4DCF2]">
                দুনিয়ার জীবন, মৃত্যু ও বারযাখ, কিয়ামত ও হাশর, হিসাব-মীযান-সিরাত এবং জান্নাত ও জাহান্নামের নির্ভরযোগ্য ধারাবাহিক আলোচনা।
              </p>
            </div>
          </div>
          <div className="flex shrink-0 flex-wrap items-center gap-2.5">
            <button
              type="button"
              onClick={() => onNavigateTab('family')}
              className="qs-btn-ghost min-h-[44px]"
            >
              <HeartHandshake className="h-4 w-4 text-[#047857] dark:text-emerald-300" />
              পরিবার ও সুন্নাহ
            </button>
            <button
              type="button"
              onClick={() => {
                triggerHaptic(20);
                onNavigateTab('akhirah');
              }}
              className="qs-btn-primary min-h-[44px]"
            >
              <Scroll className="h-4 w-4" />
              আখিরাত বিভাগ খুলুন
            </button>
          </div>
        </div>
      </section>
    </div>
  );
};
