import React, { useState } from 'react';
import {
  BookOpen,
  CheckCircle2,
  ChevronRight,
  Compass,
  FileText,
  Flame,
  Scale,
  Scroll,
  Shield,
  Sparkles,
  SunMedium,
} from 'lucide-react';
import { AKHIRAH_CHAPTERS, AkhirahChapter } from '../data/akhirahChapters';
import { playClickSound } from '../engine/soundEngine';
import { toBnDigits, triggerHaptic } from '../storage/localVault';

export const AkhirahView: React.FC = () => {
  const [selectedId, setSelectedId] = useState<string>(AKHIRAH_CHAPTERS[0].id);
  const [readingMode, setReadingMode] = useState<boolean>(false);
  const [fontSize, setFontSize] = useState<'sm' | 'base' | 'lg' | 'xl'>('base');
  const [bookmarkedIds, setBookmarkedIds] = useState<Record<string, boolean>>({});

  const activeChapter =
    AKHIRAH_CHAPTERS.find((c) => c.id === selectedId) || AKHIRAH_CHAPTERS[0];

  const handleSelectChapter = (id: string) => {
    triggerHaptic(15);
    playClickSound('click');
    setSelectedId(id);
    setReadingMode(false);
  };

  const toggleBookmark = (id: string) => {
    triggerHaptic(20);
    playClickSound('toggle');
    setBookmarkedIds((prev) => ({ ...prev, [id]: !prev[id] }));
  };

  const fontSizeClass = {
    sm: 'text-xs leading-relaxed',
    base: 'text-sm leading-relaxed sm:text-base sm:leading-relaxed',
    lg: 'text-base leading-loose sm:text-lg sm:leading-loose',
    xl: 'text-lg leading-loose sm:text-xl sm:leading-loose',
  }[fontSize];

  return (
    <div className="space-y-6">
      {/* Header Banner */}
      <div className="qs-hero-gradient relative overflow-hidden rounded-3xl p-6 text-white sm:p-8">
        <div className="relative z-10 flex flex-col gap-4 sm:flex-row sm:items-center sm:justify-between">
          <div>
            <div className="inline-flex items-center gap-2 rounded-xl bg-white/15 px-3.5 py-1 text-xs font-bold text-cyan-200 backdrop-blur-sm">
              <Scroll className="h-3.5 w-3.5" />
              <span>কুরআন ও সুন্নাহ ভিত্তিক নির্ভরযোগ্য পরকাল জ্ঞান</span>
            </div>
            <h1 className="mt-3 text-2xl font-black sm:text-3xl">আখিরাত — পরকালের যাত্রা</h1>
            <p className="mt-1.5 max-w-2xl text-sm leading-relaxed text-sky-100">
              দুনিয়ার জীবন ক্ষণস্থায়ী, আর আখিরাত চিরস্থায়ী। সৃষ্টিতত্ত্ব, বারযাখ, কিয়ামত, হিসাব-নিকাশ,
              মীযান, সিরাত, জান্নাত ও জাহান্নামের নির্ভরযোগ্য দালিলিক জ্ঞান।
            </p>
          </div>

          <div className="flex shrink-0 items-center gap-2">
            <button
              type="button"
              onClick={() => {
                triggerHaptic(15);
                setReadingMode((m) => !m);
              }}
              className="inline-flex min-h-[42px] cursor-pointer items-center gap-2 rounded-2xl bg-white px-4 py-2.5 text-xs font-bold text-[#072352] shadow-lg transition-transform active:scale-95"
            >
              <BookOpen className="h-4 w-4 text-emerald-600" />
              {readingMode ? 'চ্যাপ্টার লিস্ট দেখুন' : 'রিডিং মোড'}
            </button>
          </div>
        </div>
      </div>

      {/* Main Grid: Sidebar Chapters + Chapter Detail / Reading Mode */}
      <div className="grid grid-cols-1 gap-6 lg:grid-cols-12">
        {/* Chapters Navigation Sidebar */}
        <div
          className={`space-y-2.5 lg:col-span-4 ${readingMode ? 'hidden lg:block' : 'block'}`}
        >
          <div className="flex items-center justify-between px-1 text-xs font-bold text-[#54708C] dark:text-[#9AB5D2]">
            <span>মোট অধ্যায়: {toBnDigits(AKHIRAH_CHAPTERS.length)}টি</span>
            <span>সহিহ দলিল ও রেফারেন্সযুক্ত</span>
          </div>

          <div className="space-y-2">
            {AKHIRAH_CHAPTERS.map((ch, idx) => {
              const active = ch.id === selectedId;
              const bookmarked = bookmarkedIds[ch.id];
              return (
                <button
                  key={ch.id}
                  type="button"
                  onClick={() => handleSelectChapter(ch.id)}
                  className={`group flex w-full cursor-pointer items-start justify-between gap-3 rounded-2xl border p-4 text-left transition-all ${
                    active
                      ? 'border-[#0891B2] bg-gradient-to-r from-blue-600 to-cyan-600 text-white shadow-lg shadow-cyan-600/25'
                      : 'border-[#D5E4F4] bg-white text-[#081D38] hover:border-cyan-400 dark:border-[#1B3559] dark:bg-[#08172E] dark:text-white'
                  }`}
                >
                  <div className="flex items-start gap-3">
                    <span
                      className={`flex h-7 w-7 shrink-0 items-center justify-center rounded-xl text-xs font-black ${
                        active
                          ? 'bg-white/20 text-white'
                          : 'bg-[#EAF3FF] text-[#1D4ED8] dark:bg-[#132A4D] dark:text-cyan-300'
                      }`}
                    >
                      {toBnDigits(idx + 1)}
                    </span>
                    <div>
                      <span className="block text-sm font-black leading-snug">{ch.titleBn}</span>
                      <span
                        className={`mt-0.5 block text-xs font-medium ${
                          active ? 'text-sky-100' : 'text-[#54708C] dark:text-[#9AB5D2]'
                        }`}
                      >
                        {ch.subtitleBn}
                      </span>
                    </div>
                  </div>

                  {bookmarked && (
                    <span className="shrink-0 text-amber-300">★</span>
                  )}
                </button>
              );
            })}
          </div>
        </div>

        {/* Chapter Detail Reader Area */}
        <div className={`space-y-6 lg:col-span-8 ${readingMode ? 'lg:col-span-12' : ''}`}>
          <div className="qs-surface p-6 sm:p-8">
            {/* Toolbar for Reading customization */}
            <div className="flex flex-wrap items-center justify-between gap-3 border-b border-[#E3EDF7] pb-4 dark:border-[#1B3559]">
              <div className="flex items-center gap-2">
                <span className="rounded-xl bg-cyan-100 px-3 py-1 text-xs font-extrabold text-cyan-800 dark:bg-cyan-950/70 dark:text-cyan-300">
                  অধ্যায় {toBnDigits(AKHIRAH_CHAPTERS.findIndex((c) => c.id === selectedId) + 1)}
                </span>
                <span className="text-xs font-bold text-[#54708C] dark:text-[#9AB5D2]">
                  {activeChapter.reviewStatus}
                </span>
              </div>

              <div className="flex items-center gap-3">
                <div className="flex items-center gap-1 rounded-xl border border-[#D5E4F4] bg-[#F4F9FF] p-1 dark:border-[#1B3559] dark:bg-[#0D1F38]">
                  {(['sm', 'base', 'lg', 'xl'] as const).map((sz) => (
                    <button
                      key={sz}
                      type="button"
                      onClick={() => setFontSize(sz)}
                      className={`cursor-pointer rounded-lg px-2.5 py-1 text-xs font-bold transition-colors ${
                        fontSize === sz
                          ? 'bg-[#0B5ED7] text-white'
                          : 'text-[#54708C] hover:text-[#0C213A] dark:text-[#9AB5D2] dark:hover:text-white'
                      }`}
                    >
                      {sz === 'sm' ? 'ছোট' : sz === 'base' ? 'স্বাভাবিক' : sz === 'lg' ? 'বড়' : 'খুব বড়'}
                    </button>
                  ))}
                </div>

                <button
                  type="button"
                  onClick={() => toggleBookmark(activeChapter.id)}
                  className={`flex min-h-[38px] min-w-[38px] cursor-pointer items-center justify-center rounded-xl border transition-colors ${
                    bookmarkedIds[activeChapter.id]
                      ? 'border-amber-400 bg-amber-50 text-amber-600 dark:bg-amber-950/40 dark:text-amber-300'
                      : 'border-[#D5E4F4] text-[#54708C] hover:bg-black/5 dark:border-[#1B3559] dark:text-[#9AB5D2]'
                  }`}
                  aria-label="বুকমার্ক"
                >
                  ★
                </button>
              </div>
            </div>

            {/* Title & Subtitle */}
            <div className="mt-6">
              <h2 className="text-xl font-black text-[#0C213A] dark:text-white sm:text-2xl">
                {activeChapter.titleBn}
              </h2>
              <p className="mt-1 text-sm font-semibold text-[#0891B2] dark:text-cyan-300">
                {activeChapter.subtitleBn}
              </p>
            </div>

            {/* Introduction */}
            <div className={`mt-6 text-[#1A3653] dark:text-[#E2EFFA] ${fontSizeClass}`}>
              <p className="leading-relaxed">{activeChapter.introductionBn}</p>
            </div>

            {/* Quranic Reference Box */}
            <div className="mt-6 rounded-2xl border border-emerald-500/30 bg-emerald-500/8 p-5 dark:bg-emerald-950/20">
              <div className="flex items-center gap-2 text-xs font-black text-emerald-700 dark:text-emerald-300">
                <Sparkles className="h-4 w-4" />
                <span>কুরআনের দলিল · {activeChapter.quranRef.surah}</span>
              </div>
              <p className="font-arabic mt-3 text-right text-2xl text-[#047857] dark:text-emerald-200">
                {activeChapter.quranRef.arabic}
              </p>
              <p className="mt-2 text-sm font-semibold text-[#0891B2] dark:text-cyan-300">
                {activeChapter.quranRef.pronunciation}
              </p>
              <p className={`mt-2 font-bold text-[#0C213A] dark:text-white ${fontSizeClass}`}>
                “{activeChapter.quranRef.translationBn}”
              </p>
            </div>

            {/* Hadith Reference Box */}
            <div className="mt-5 rounded-2xl border border-blue-500/30 bg-blue-500/8 p-5 dark:bg-blue-950/20">
              <div className="flex items-center gap-2 text-xs font-black text-blue-700 dark:text-blue-300">
                <Scroll className="h-4 w-4" />
                <span>সহিহ হাদিস · {activeChapter.hadithRef.source}</span>
              </div>
              <p className={`mt-3 font-semibold text-[#0C213A] dark:text-white ${fontSizeClass}`}>
                “{activeChapter.hadithRef.textBn}”
              </p>
              <p className="mt-2 text-xs font-bold text-emerald-600 dark:text-emerald-400">
                হাদিসের মান: {activeChapter.hadithRef.grade}
              </p>
            </div>

            {/* Detailed Body Sections */}
            <div className="mt-6 space-y-5">
              {activeChapter.sections.map((sec, idx) => (
                <div key={idx} className="rounded-2xl border border-[#E3EDF7] bg-[#F7FAFC] p-5 dark:border-[#1B3559] dark:bg-[#0A182E]">
                  <h3 className="text-base font-extrabold text-[#0C213A] dark:text-white">
                    {toBnDigits(idx + 1)}. {sec.headingBn}
                  </h3>
                  <p className={`mt-2.5 text-[#2C4A6B] dark:text-[#C5DCF2] ${fontSizeClass}`}>
                    {sec.contentBn}
                  </p>
                </div>
              ))}
            </div>

            {/* Practical Actionable Takeaway / Lessons */}
            <div className="mt-6 rounded-2xl border border-violet-500/30 bg-violet-500/8 p-5 dark:bg-violet-950/20">
              <h3 className="text-sm font-black text-violet-800 dark:text-violet-300">
                প্রধান শিক্ষা ও করণীয়
              </h3>
              <ul className="mt-3 space-y-2">
                {activeChapter.actionableLessons.map((lesson, idx) => (
                  <li key={idx} className="flex items-start gap-2.5 text-sm text-[#1A3653] dark:text-[#E2EFFA]">
                    <CheckCircle2 className="mt-0.5 h-4 w-4 shrink-0 text-violet-600 dark:text-violet-400" />
                    <span>{lesson}</span>
                  </li>
                ))}
              </ul>
            </div>

            {/* Source & Reference Box */}
            <div className="mt-6 border-t border-[#E3EDF7] pt-5 text-xs text-[#54708C] dark:border-[#1B3559] dark:text-[#9AB5D2]">
              <div className="flex flex-wrap items-center justify-between gap-2">
                <div>
                  <span className="font-bold text-[#0C213A] dark:text-white">রেফারেন্স গ্রন্থ:</span>{' '}
                  {activeChapter.referenceBook}
                </div>
                <div>
                  <span className="font-bold text-[#0C213A] dark:text-white">সংকলক/আলেম:</span>{' '}
                  {activeChapter.scholarReviewer}
                </div>
              </div>
            </div>
          </div>
        </div>
      </div>
    </div>
  );
};
