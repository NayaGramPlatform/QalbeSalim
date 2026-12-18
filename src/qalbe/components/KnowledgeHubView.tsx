import React, { useMemo, useState } from 'react';
import {
  ArrowLeft,
  Bookmark,
  BookOpen,
  CheckCircle2,
  Clock,
  Info,
  Scroll,
  Search,
} from 'lucide-react';
import {
  ISLAMIC_KNOWLEDGE_ARTICLES,
  IslamicKnowledgeArticle,
  KNOWLEDGE_CATEGORIES,
  KnowledgeCategory,
} from '../data/islamicKnowledgeLibrary';
import { playClickSound } from '../engine/soundEngine';
import {
  KnowledgeProgressState,
  loadKnowledgeProgress,
  markArticleRead,
  toggleArticleBookmark,
} from '../storage/knowledgeProgress';
import { toBnDigits, triggerHaptic } from '../storage/localVault';

interface KnowledgeHubViewProps {
  initialCategory?: KnowledgeCategory | 'all';
  initialArticleId?: string | null;
  onProgressChange?: (next: KnowledgeProgressState) => void;
}

export const KnowledgeHubView: React.FC<KnowledgeHubViewProps> = ({
  initialCategory = 'all',
  initialArticleId = null,
  onProgressChange,
}) => {
  const [selectedCategory, setSelectedCategory] = useState<KnowledgeCategory | 'all'>(
    initialCategory
  );
  const [query, setQuery] = useState('');
  const [activeArticleId, setActiveArticleId] = useState<string | null>(initialArticleId);
  const [fontSize, setFontSize] = useState<'base' | 'lg' | 'xl'>('base');
  const [progress, setProgress] = useState<KnowledgeProgressState>(() => loadKnowledgeProgress());

  const activeArticle: IslamicKnowledgeArticle | undefined = useMemo(
    () => ISLAMIC_KNOWLEDGE_ARTICLES.find((a) => a.id === activeArticleId),
    [activeArticleId]
  );

  const filteredArticles = useMemo(() => {
    const q = query.trim().toLowerCase();
    return ISLAMIC_KNOWLEDGE_ARTICLES.filter((a) => {
      if (selectedCategory !== 'all' && a.category !== selectedCategory) return false;
      if (!q) return true;
      return (
        a.titleBn.toLowerCase().includes(q) ||
        a.subtitleBn.toLowerCase().includes(q) ||
        a.categoryLabelBn.toLowerCase().includes(q) ||
        a.introductionBn.toLowerCase().includes(q)
      );
    });
  }, [query, selectedCategory]);

  const openArticle = (article: IslamicKnowledgeArticle) => {
    triggerHaptic(18);
    playClickSound('click');
    setActiveArticleId(article.id);
    const updated = markArticleRead(article.id, article.titleBn);
    setProgress(updated);
    onProgressChange?.(updated);
    window.scrollTo({ top: 0, behavior: 'smooth' });
  };

  const handleBookmark = (id: string) => {
    triggerHaptic(18);
    playClickSound('toggle');
    const updated = toggleArticleBookmark(id);
    setProgress(updated);
    onProgressChange?.(updated);
  };

  const bodySizeClass =
    fontSize === 'xl'
      ? 'text-lg leading-[1.95]'
      : fontSize === 'lg'
        ? 'text-base leading-[1.9]'
        : 'text-[15px] leading-[1.85]';

  if (activeArticle) {
    const isBookmarked = progress.bookmarkedArticleIds.includes(activeArticle.id);
    return (
      <div className="space-y-6">
        <div className="flex flex-wrap items-center justify-between gap-3">
          <button
            type="button"
            onClick={() => {
              playClickSound('click');
              setActiveArticleId(null);
            }}
            className="qs-btn-ghost min-h-[42px]"
          >
            <ArrowLeft className="h-4 w-4" />
            সব আলোচনায় ফিরুন
          </button>

          <div className="flex items-center gap-2">
            <div className="flex items-center gap-1 rounded-xl border border-[#C2DCF0] bg-white p-1 dark:border-[#1E4068] dark:bg-[#0B1E36]">
              {(['base', 'lg', 'xl'] as const).map((sz) => (
                <button
                  key={sz}
                  type="button"
                  onClick={() => setFontSize(sz)}
                  className={`min-h-[34px] cursor-pointer rounded-lg px-2.5 text-xs font-bold transition-colors ${
                    fontSize === sz
                      ? 'bg-[#0284C7] text-white'
                      : 'text-[#3F5C79] hover:text-[#0B2545] dark:text-[#A3C2E0] dark:hover:text-white'
                  }`}
                >
                  {sz === 'base' ? 'স্বাভাবিক' : sz === 'lg' ? 'বড়' : 'খুব বড়'}
                </button>
              ))}
            </div>

            <button
              type="button"
              onClick={() => handleBookmark(activeArticle.id)}
              className={`inline-flex min-h-[42px] cursor-pointer items-center gap-1.5 rounded-xl border px-3.5 text-xs font-bold transition-colors ${
                isBookmarked
                  ? 'border-emerald-500 bg-emerald-50 text-emerald-800 dark:border-emerald-400 dark:bg-emerald-950/60 dark:text-emerald-200'
                  : 'border-[#C2DCF0] bg-white text-[#0B2545] hover:bg-[#EFF8FF] dark:border-[#1E4068] dark:bg-[#0B1E36] dark:text-[#DCEBFA]'
              }`}
            >
              <Bookmark className="h-4 w-4" />
              {isBookmarked ? 'সংরক্ষিত' : 'সংরক্ষণ করুন'}
            </button>
          </div>
        </div>

        <article className="qs-surface overflow-hidden p-6 sm:p-8 lg:p-10">
          {/* Clean unboxed metadata row */}
          <div className="flex flex-wrap items-center gap-x-2.5 gap-y-1 text-xs font-semibold text-[#0F5D75] dark:text-cyan-300">
            <span>{activeArticle.categoryLabelBn}</span>
            <span aria-hidden="true">·</span>
            <span className="inline-flex items-center gap-1 tabular-nums">
              <Clock className="h-3.5 w-3.5" />
              পাঠের আনুমানিক সময় {toBnDigits(activeArticle.readMinutes)} মিনিট
            </span>
            <span aria-hidden="true">·</span>
            <span>প্রামাণ্য উৎসযুক্ত</span>
          </div>

          {/* 1. Title */}
          <h1 className="text-balance mt-3 text-2xl font-bold leading-snug text-[#0B2545] dark:text-white sm:text-3xl">
            {activeArticle.titleBn}
          </h1>
          <p className="mt-2 max-w-3xl text-base leading-relaxed text-[#385874] dark:text-[#B9D3EB]">
            {activeArticle.subtitleBn}
          </p>

          {/* 2. Introduction */}
          <section className="mt-7 border-t border-[#DCEBF6] pt-6 dark:border-[#1C3B61]">
            <h2 className="text-lg font-bold text-[#0B2545] dark:text-white">ভূমিকা</h2>
            <p className={`mt-2.5 max-w-[70ch] text-[#1A3550] dark:text-[#E2EFFB] ${bodySizeClass}`}>
              {activeArticle.introductionBn}
            </p>
          </section>

          {/* 3. Historical Context */}
          <section className="mt-6 rounded-2xl border border-[#CBE2F2] bg-[#F4FAFF] p-5 dark:border-[#1E4068] dark:bg-[#08182C]">
            <h2 className="text-base font-bold text-[#0B2545] dark:text-cyan-200">
              ঐতিহাসিক প্রেক্ষাপট ও পরিচিতি
            </h2>
            <p className={`mt-2 max-w-[70ch] text-[#1E3B56] dark:text-[#D1E4F7] ${bodySizeClass}`}>
              {activeArticle.historicalContextBn}
            </p>
          </section>

          {/* 4. Chapters / Detailed Narrative */}
          <div className="mt-7 space-y-6">
            {activeArticle.chapters.map((chapter, idx) => (
              <section key={idx} className="space-y-2">
                <h2 className="text-lg font-bold text-[#0B2545] dark:text-white">
                  {chapter.chapterTitleBn}
                </h2>
                <p className={`max-w-[70ch] text-[#1A3550] dark:text-[#DCEBFA] ${bodySizeClass}`}>
                  {chapter.bodyBn}
                </p>
              </section>
            ))}
          </div>

          {/* 5. Quran & Sahih Hadith Evidence */}
          <section className="mt-8 grid grid-cols-1 gap-5 lg:grid-cols-2">
            <div className="rounded-2xl border border-[#A7DFCB] bg-[#F0FBF6] p-5 dark:border-emerald-700/60 dark:bg-emerald-950/30">
              <div className="text-xs font-bold text-[#065F46] dark:text-emerald-300">
                কুরআনের আয়াত · {activeArticle.quranEvidence.surahRef}
              </div>
              <p className="font-arabic mt-3 text-right text-2xl leading-[2.1] text-[#064E3B] dark:text-emerald-100">
                {activeArticle.quranEvidence.arabic}
              </p>
              <p className="mt-2 text-xs font-semibold text-[#0F5D75] dark:text-cyan-300">
                উচ্চারণ: {activeArticle.quranEvidence.pronunciationBn}
              </p>
              <p className={`mt-2 text-[#0B2545] dark:text-white ${bodySizeClass}`}>
                “{activeArticle.quranEvidence.translationBn}”
              </p>
            </div>

            <div className="rounded-2xl border border-[#BBDDF2] bg-[#F2F9FF] p-5 dark:border-sky-700/60 dark:bg-sky-950/30">
              <div className="text-xs font-bold text-[#0369A1] dark:text-sky-300">
                সহিহ হাদিস · {activeArticle.hadithEvidence.bookRef} · মান: {activeArticle.hadithEvidence.grade}
              </div>
              {activeArticle.hadithEvidence.arabic && (
                <p className="font-arabic mt-3 text-right text-xl leading-[2.1] text-[#0B3B61] dark:text-sky-100">
                  {activeArticle.hadithEvidence.arabic}
                </p>
              )}
              <p className={`mt-3 text-[#0B2545] dark:text-white ${bodySizeClass}`}>
                {activeArticle.hadithEvidence.textBn}
              </p>
            </div>
          </section>

          {/* 6. Key Lessons */}
          <section className="mt-8 border-t border-[#DCEBF6] pt-6 dark:border-[#1C3B61]">
            <h2 className="text-lg font-bold text-[#0B2545] dark:text-white">
              ব্যাখ্যা ও শিক্ষণীয় দিক
            </h2>
            <ul className="mt-3 space-y-2.5">
              {activeArticle.lessonsBn.map((lesson, idx) => (
                <li
                  key={idx}
                  className={`flex items-start gap-2.5 text-[#1A3550] dark:text-[#E2EFFB] ${bodySizeClass}`}
                >
                  <CheckCircle2 className="mt-1 h-4 w-4 shrink-0 text-[#059669] dark:text-emerald-400" />
                  <span>{lesson}</span>
                </li>
              ))}
            </ul>
          </section>

          {/* 7. Modern Life Application */}
          <section className="mt-6 rounded-2xl border border-[#BBDDF2] bg-[#F4FAFF] p-5 dark:border-[#1E4068] dark:bg-[#08182C]">
            <h2 className="text-base font-bold text-[#0B2545] dark:text-cyan-200">
              বর্তমান জীবনের সঙ্গে সম্পর্ক ও বাস্তব প্রয়োগ
            </h2>
            <p className={`mt-2 max-w-[70ch] text-[#1E3B56] dark:text-[#D1E4F7] ${bodySizeClass}`}>
              {activeArticle.modernApplicationBn}
            </p>
          </section>

          {/* 8. Conclusion & Reflection */}
          <section className="mt-7 border-t border-[#DCEBF6] pt-6 dark:border-[#1C3B61]">
            <h2 className="text-lg font-bold text-[#0B2545] dark:text-white">
              উপসংহার ও চিন্তার বিষয়
            </h2>
            <p className={`mt-2 max-w-[70ch] text-[#1A3550] dark:text-[#E2EFFB] ${bodySizeClass}`}>
              {activeArticle.conclusionBn}
            </p>
            <p className="mt-4 rounded-2xl border border-[#A7DFCB] bg-[#ECFDF5] px-4 py-3 text-sm font-semibold text-[#065F46] dark:border-emerald-800 dark:bg-emerald-950/40 dark:text-emerald-200">
              চিন্তার প্রশ্ন: {activeArticle.reflectionQuestionBn}
            </p>
          </section>

          {/* Difference of Opinion Notice (if applicable) */}
          {activeArticle.differenceOfOpinionNoteBn && (
            <div className="mt-6 flex items-start gap-2.5 rounded-2xl border border-amber-300/80 bg-amber-50 p-4 text-sm text-amber-950 dark:border-amber-700/60 dark:bg-amber-950/30 dark:text-amber-100">
              <Info className="mt-0.5 h-4 w-4 shrink-0 text-amber-700 dark:text-amber-300" />
              <p className="leading-relaxed">{activeArticle.differenceOfOpinionNoteBn}</p>
            </div>
          )}

          {/* Authentic References List */}
          <section className="mt-7 border-t border-[#DCEBF6] pt-6 dark:border-[#1C3B61]">
            <h2 className="flex items-center gap-2 text-base font-bold text-[#0B2545] dark:text-white">
              <Scroll className="h-4 w-4 text-[#0284C7] dark:text-cyan-300" />
              তথ্যসূত্র ও রেফারেন্স
            </h2>
            <div className="mt-3 divide-y divide-[#E1EEF7] dark:divide-[#1A3658]">
              {activeArticle.references.map((ref, idx) => (
                <div key={idx} className="flex flex-wrap items-baseline justify-between gap-2 py-2.5 text-sm">
                  <div>
                    <span className="font-semibold text-[#0B2545] dark:text-white">
                      {ref.authorOrBook}
                    </span>
                    <span className="mx-2 text-[#64748B]">·</span>
                    <span className="text-[#385874] dark:text-[#B9D3EB]">{ref.citation}</span>
                  </div>
                  {ref.gradeOrNote && (
                    <span className="text-xs font-bold text-[#047857] dark:text-emerald-300">
                      মান: {ref.gradeOrNote}
                    </span>
                  )}
                </div>
              ))}
            </div>
            <p className="mt-3 text-xs leading-relaxed text-[#4F6B88] dark:text-[#98B5D1]">
              সতর্কতা: এখানে প্রদত্ত তথ্যসমূহ কুরআন, সহিহ হাদিস ও প্রতিষ্ঠিত ধ্রুপদী ইসলামী গ্রন্থাবলি থেকে সংকলিত। দুর্বল বা যাচাইহীন বর্ণনা পরিহার করা হয়েছে। জটিল বা ব্যক্তিগত ফিকহি মাসআলার ক্ষেত্রে অবশ্যই স্থানীয় বিশ্বস্ত ও যোগ্য আলেমের পরামর্শ গ্রহণ করুন।
            </p>
          </section>
        </article>
      </div>
    );
  }

  return (
    <div className="space-y-6">
      {/* Bright serene header */}
      <section className="qs-hero-gradient rounded-3xl p-6 sm:p-8">
        <div className="flex flex-col gap-4 md:flex-row md:items-center md:justify-between">
          <div className="max-w-2xl">
            <p className="text-xs font-bold text-[#0369A1] dark:text-cyan-300">
              গভীর, প্রামাণ্য ও কাঠামোবদ্ধ ইসলামিক জ্ঞানভাণ্ডার
            </p>
            <h1 className="mt-1.5 text-2xl font-bold text-[#0B2545] dark:text-white sm:text-3xl">
              ইতিহাস, আত্মশুদ্ধি ও ইসলামিক প্রশ্নোত্তর
            </h1>
            <p className="mt-2 text-sm leading-relaxed text-[#355370] dark:text-[#C4DCF2] sm:text-base">
              প্রতিটি আলোচনা ৮টি ধারাবাহিক অংশে সাজানো—ভূমিকা, ঐতিহাসিক প্রেক্ষাপট, বিস্তারিত বিবরণ, কুরআন ও সহিহ হাদিস, শিক্ষণীয় দিক, আধুনিক প্রয়োগ, উপসংহার ও নির্ভরযোগ্য রেফারেন্স।
            </p>
          </div>
          <div className="shrink-0 rounded-2xl border border-[#BBDDF2] bg-white/90 px-5 py-3.5 text-left dark:border-[#1F4E78] dark:bg-[#081A30]/85">
            <p className="text-xs font-semibold text-[#476582] dark:text-[#9CBAD6]">
              আপনার পঠন অগ্রগতি
            </p>
            <p className="font-display tabular-nums mt-0.5 text-2xl font-bold text-[#047857] dark:text-emerald-300">
              {toBnDigits(progress.readArticleIds.length)} / {toBnDigits(ISLAMIC_KNOWLEDGE_ARTICLES.length)}
            </p>
            <p className="text-xs text-[#476582] dark:text-[#9CBAD6]">
              সংরক্ষিত: {toBnDigits(progress.bookmarkedArticleIds.length)}টি
            </p>
          </div>
        </div>
      </section>

      {/* Search & Filter */}
      <div className="flex flex-col gap-3 sm:flex-row sm:items-center">
        <div className="relative flex-1">
          <Search className="pointer-events-none absolute left-3.5 top-1/2 h-4 w-4 -translate-y-1/2 text-[#476582]" />
          <input
            type="search"
            value={query}
            onChange={(e) => setQuery(e.target.value)}
            placeholder="নবী, সাহাবি, ইতিহাস বা বিষয় খুঁজুন..."
            className="qs-input pl-10"
          />
        </div>
      </div>

      {/* Interactive Filter Tabs */}
      <div className="flex items-center gap-1.5 overflow-x-auto pb-1">
        <button
          type="button"
          onClick={() => setSelectedCategory('all')}
          className={`min-h-[40px] cursor-pointer whitespace-nowrap shrink-0 rounded-xl px-4 text-xs font-bold transition-colors ${
            selectedCategory === 'all'
              ? 'bg-[#0284C7] text-white'
              : 'border border-[#C2DCF0] bg-white text-[#1E3B56] hover:bg-[#EFF8FF] dark:border-[#1E4068] dark:bg-[#0B1E36] dark:text-[#D5E6FA]'
          }`}
        >
          সব বিভাগ
        </button>
        {KNOWLEDGE_CATEGORIES.map((cat) => (
          <button
            key={cat.id}
            type="button"
            onClick={() => setSelectedCategory(cat.id)}
            className={`min-h-[40px] cursor-pointer whitespace-nowrap shrink-0 rounded-xl px-4 text-xs font-bold transition-colors ${
              selectedCategory === cat.id
                ? 'bg-[#0284C7] text-white'
                : 'border border-[#C2DCF0] bg-white text-[#1E3B56] hover:bg-[#EFF8FF] dark:border-[#1E4068] dark:bg-[#0B1E36] dark:text-[#D5E6FA]'
            }`}
          >
            {cat.labelBn}
          </button>
        ))}
      </div>

      {/* Article Cards Grid */}
      {filteredArticles.length === 0 ? (
        <div className="qs-surface p-8 text-center text-sm text-[#476582] dark:text-[#9CBAD6]">
          আপনার অনুসন্ধানের সাথে মিলে এমন কোনো আলোচনা পাওয়া যায়নি। অন্য শব্দ দিয়ে চেষ্টা করুন।
        </div>
      ) : (
        <div className="grid grid-cols-1 gap-5 md:grid-cols-2">
          {filteredArticles.map((article) => {
            const isRead = progress.readArticleIds.includes(article.id);
            const isBookmarked = progress.bookmarkedArticleIds.includes(article.id);
            return (
              <article
                key={article.id}
                className="qs-surface flex flex-col justify-between p-6 transition-shadow hover:shadow-md"
              >
                <div>
                  <div className="flex flex-wrap items-center justify-between gap-2 text-xs font-semibold text-[#0F5D75] dark:text-cyan-300">
                    <span>
                      {article.categoryLabelBn} · {toBnDigits(article.readMinutes)} মিনিট পাঠ
                    </span>
                    {isRead && (
                      <span className="inline-flex items-center gap-1 text-[#047857] dark:text-emerald-300">
                        <CheckCircle2 className="h-3.5 w-3.5" />
                        পঠিত
                      </span>
                    )}
                  </div>
                  <h2 className="mt-2.5 text-lg font-bold leading-snug text-[#0B2545] dark:text-white">
                    {article.titleBn}
                  </h2>
                  <p className="mt-2 text-sm leading-relaxed text-[#385874] dark:text-[#B9D3EB]">
                    {article.introductionBn.slice(0, 155)}...
                  </p>
                </div>

                <div className="mt-5 flex items-center justify-between gap-3 border-t border-[#E1EEF7] pt-4 dark:border-[#1A3658]">
                  <button
                    type="button"
                    onClick={() => openArticle(article)}
                    className="inline-flex min-h-[40px] cursor-pointer items-center gap-1.5 text-sm font-bold text-[#0369A1] hover:underline dark:text-cyan-300"
                  >
                    <BookOpen className="h-4 w-4" />
                    সম্পূর্ণ আলোচনা পড়ুন
                  </button>
                  <button
                    type="button"
                    onClick={() => handleBookmark(article.id)}
                    aria-label={isBookmarked ? 'সংরক্ষণ সরান' : 'সংরক্ষণ করুন'}
                    className={`flex min-h-[40px] min-w-[40px] cursor-pointer items-center justify-center rounded-xl border transition-colors ${
                      isBookmarked
                        ? 'border-emerald-500 bg-emerald-50 text-emerald-700 dark:border-emerald-400 dark:bg-emerald-950/60 dark:text-emerald-300'
                        : 'border-[#CBE2F2] text-[#476582] hover:bg-[#EFF8FF] dark:border-[#1E4068] dark:text-[#9CBAD6]'
                    }`}
                  >
                    <Bookmark className="h-4 w-4" />
                  </button>
                </div>
              </article>
            );
          })}
        </div>
      )}
    </div>
  );
};
