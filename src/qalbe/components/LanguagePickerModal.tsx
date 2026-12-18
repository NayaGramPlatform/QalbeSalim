import React, { useState } from 'react';
import { Check, Globe, Search, X } from 'lucide-react';
import { QALBE_28_LANGUAGES } from '../data/qalbeLanguages';

interface LanguagePickerModalProps {
  open: boolean;
  selectedCode: string;
  onSelect: (code: string) => void;
  onClose: () => void;
}

export const LanguagePickerModal: React.FC<LanguagePickerModalProps> = ({
  open,
  selectedCode,
  onSelect,
  onClose,
}) => {
  const [search, setSearch] = useState('');
  if (!open) return null;

  const q = search.trim().toLowerCase();
  const filtered = QALBE_28_LANGUAGES.filter(
    (l) =>
      !q ||
      l.nativeName.toLowerCase().includes(q) ||
      l.englishName.toLowerCase().includes(q) ||
      l.code.toLowerCase().includes(q)
  );

  return (
    <div
      className="fixed inset-0 z-50 flex items-center justify-center bg-[#061529]/55 p-4 backdrop-blur-sm"
      role="dialog"
      aria-modal="true"
      aria-label="ভাষা নির্বাচন"
    >
      <div className="qs-surface flex max-h-[85vh] w-full max-w-2xl flex-col overflow-hidden bg-white dark:bg-[#0B1E36]">
        <div className="flex items-center justify-between border-b border-[#DCEBF6] px-6 py-4 dark:border-[#1E3F66]">
          <div className="flex items-center gap-2.5">
            <Globe className="h-5 w-5 text-[#0284C7] dark:text-cyan-300" />
            <div>
              <h2 className="text-base font-bold text-[#0B2545] dark:text-white">
                ভাষা নির্বাচন করুন (২৮টি ভাষা)
              </h2>
              <p className="text-xs text-[#4B6884] dark:text-[#9CBAD6]">
                কুরআনের আরবি আয়াত সর্বদা অপরিবর্তিত থাকে
              </p>
            </div>
          </div>
          <button
            type="button"
            onClick={onClose}
            aria-label="বন্ধ করুন"
            className="flex min-h-[40px] min-w-[40px] cursor-pointer items-center justify-center rounded-xl text-[#4B6884] hover:bg-[#EFF8FF] dark:text-[#A3C2E0] dark:hover:bg-[#132E4D]"
          >
            <X className="h-5 w-5" />
          </button>
        </div>

        <div className="border-b border-[#DCEBF6] px-6 py-3 dark:border-[#1E3F66]">
          <div className="relative">
            <Search className="pointer-events-none absolute left-3.5 top-1/2 h-4 w-4 -translate-y-1/2 text-[#4B6884]" />
            <input
              type="search"
              value={search}
              onChange={(e) => setSearch(e.target.value)}
              placeholder="ভাষা খুঁজুন (English, বাংলা, العربية, اردو)..."
              className="qs-input pl-10"
            />
          </div>
        </div>

        <div className="grid flex-1 grid-cols-1 gap-2 overflow-y-auto p-5 sm:grid-cols-2">
          {filtered.map((lang) => {
            const active = lang.code === selectedCode;
            return (
              <button
                key={lang.code}
                type="button"
                onClick={() => {
                  onSelect(lang.code);
                  onClose();
                }}
                className={`flex min-h-[54px] cursor-pointer items-center justify-between rounded-2xl border px-4 py-2.5 text-left transition-colors ${
                  active
                    ? 'border-[#0284C7] bg-[#EFF8FF] text-[#0B2545] dark:border-cyan-400 dark:bg-[#103052] dark:text-white'
                    : 'border-[#DCEBF6] bg-white text-[#1E3B56] hover:bg-[#F5FAFF] dark:border-[#1B3A5E] dark:bg-[#08172A] dark:text-[#D5E6FA] dark:hover:bg-[#0F2744]'
                }`}
              >
                <div>
                  <span className="block text-sm font-bold">{lang.nativeName}</span>
                  <span className="block text-xs text-[#516E8B] dark:text-[#98B5D1]">
                    {lang.englishName} · {lang.dir.toUpperCase()}
                    {lang.tier === 'full' ? ' · সম্পূর্ণ' : ' · মূল UI'}
                  </span>
                </div>
                {active && <Check className="h-4 w-4 shrink-0 text-[#0284C7] dark:text-cyan-300" />}
              </button>
            );
          })}
        </div>

        <div className="border-t border-[#DCEBF6] bg-[#F4FAFF] px-6 py-3 text-xs text-[#476582] dark:border-[#1E3F66] dark:bg-[#08172A] dark:text-[#9CBAD6]">
          নোট: ওয়েব প্রিভিউতে ৭টি ভাষার মূল নেভিগেশন সক্রিয় এবং বাংলা ও ইংরেজিতে বিস্তারিত কনটেন্ট রয়েছে। ২৮টি ভাষার পূর্ণ দীর্ঘ-পাঠ অনুবাদ ধারাবাহিকভাবে মানব-যাচাইয়ের মাধ্যমে যুক্ত করা হচ্ছে।
        </div>
      </div>
    </div>
  );
};
