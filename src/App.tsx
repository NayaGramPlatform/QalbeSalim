import React, { useCallback, useEffect, useState } from 'react';
import {
  BookHeart,
  BookOpen,
  Code2,
  Globe,
  Home,
  LibraryBig,
  Moon,
  MoonStar,
  Scroll,
  Sun,
  Volume2,
  VolumeX,
} from 'lucide-react';
import {
  DiaryEntry,
  deleteDiaryEntry,
  emptyNamazLog,
  getTodayKey,
  loadDiaryEntries,
  loadVaultState,
  NamazKey,
  QalbeVaultState,
  saveDiaryEntry,
  saveVaultState,
} from './qalbe/storage/localVault';
import { HomeView } from './qalbe/components/HomeView';
import { LibraryView } from './qalbe/components/LibraryView';
import { NamazZikrView } from './qalbe/components/NamazZikrView';
import { DiaryDuaView } from './qalbe/components/DiaryDuaView';
import { TaqwaShieldModal } from './qalbe/components/TaqwaShieldModal';
import { QiblaCompassModal } from './qalbe/components/QiblaCompassModal';
import { AppLockScreen } from './qalbe/components/AppLockScreen';
import { FamilySunnahView } from './qalbe/components/FamilySunnahView';
import { AkhirahView } from './qalbe/components/AkhirahView';
import { KnowledgeHubView } from './qalbe/components/KnowledgeHubView';
import { IslamicPatternBackdrop } from './qalbe/components/IslamicPatternBackdrop';
import { LanguagePickerModal } from './qalbe/components/LanguagePickerModal';
import { FlutterCodeModal } from './qalbe/components/FlutterCodeModal';
import { OfflineIndicator, PWAInstallButton } from './qalbe/components/PWAInstallButton';
import { isSoundEnabled, playClickSound, setSoundEnabled } from './qalbe/engine/soundEngine';
import { getLanguageByCode, getUiText } from './qalbe/data/qalbeLanguages';
import { KnowledgeCategory } from './qalbe/data/islamicKnowledgeLibrary';

export type MainTab = 'home' | 'library' | 'knowledge' | 'family' | 'namaz' | 'diary' | 'akhirah';

const THEME_STORAGE_KEY = 'qalbe_salim_theme_v1';
const LANG_STORAGE_KEY = 'qalbe_salim_lang_v1';

export default function App() {
  const [vault, setVault] = useState<QalbeVaultState>(() => loadVaultState());
  const [diaryEntries, setDiaryEntries] = useState<DiaryEntry[]>([]);
  const [activeTab, setActiveTab] = useState<MainTab>('home');
  const [taqwaOpen, setTaqwaOpen] = useState(false);
  const [qiblaOpen, setQiblaOpen] = useState(false);
  const [flutterModalOpen, setFlutterModalOpen] = useState(false);
  const [langModalOpen, setLangModalOpen] = useState(false);
  const [langCode, setLangCode] = useState<string>(() => {
    try {
      return localStorage.getItem(LANG_STORAGE_KEY) || 'bn';
    } catch {
      return 'bn';
    }
  });
  const [knowledgeCategory, setKnowledgeCategory] = useState<KnowledgeCategory | 'all'>('all');
  const [knowledgeArticleId, setKnowledgeArticleId] = useState<string | null>(null);
  const [locked, setLocked] = useState<boolean>(() => Boolean(loadVaultState().pinHash));
  const [soundOn, setSoundOn] = useState<boolean>(() => isSoundEnabled());
  const [isDark, setIsDark] = useState<boolean>(() => {
    try {
      return localStorage.getItem(THEME_STORAGE_KEY) === 'dark';
    } catch {
      return false;
    }
  });

  useEffect(() => {
    const langMeta = getLanguageByCode(langCode);
    document.documentElement.lang = langMeta.code;
    document.documentElement.dir = langMeta.dir;
    try {
      localStorage.setItem(LANG_STORAGE_KEY, langCode);
    } catch {
      // Ignore storage error
    }
  }, [langCode]);

  useEffect(() => {
    const onPopState = (ev: PopStateEvent) => {
      const state = (ev.state ?? {}) as { tab?: MainTab };
      if (state.tab) {
        setActiveTab(state.tab);
      }
    };
    window.addEventListener('popstate', onPopState);
    return () => window.removeEventListener('popstate', onPopState);
  }, []);

  useEffect(() => {
    void loadDiaryEntries().then(setDiaryEntries);
  }, []);

  useEffect(() => {
    saveVaultState(vault);
  }, [vault]);

  useEffect(() => {
    const root = document.documentElement;
    if (isDark) {
      root.classList.add('dark');
    } else {
      root.classList.remove('dark');
    }
    try {
      localStorage.setItem(THEME_STORAGE_KEY, isDark ? 'dark' : 'light');
    } catch {
      // Ignore storage error
    }
  }, [isDark]);

  useEffect(() => {
    if (!vault.reminders.enabled) return;
    const labels: Record<NamazKey, string> = {
      fajr: 'ফজর',
      dhuhr: 'যোহর',
      asr: 'আসর',
      maghrib: 'মাগরিব',
      isha: 'এশা',
    };
    let lastNotified = '';
    const check = () => {
      const now = new Date();
      const hhmm = `${String(now.getHours()).padStart(2, '0')}:${String(
        now.getMinutes()
      ).padStart(2, '0')}`;
      const stamp = `${getTodayKey(now)}_${hhmm}`;
      if (stamp === lastNotified) return;
      (Object.keys(labels) as NamazKey[]).forEach((k) => {
        if (vault.reminders.times[k] === hhmm) {
          lastNotified = stamp;
          if (typeof Notification !== 'undefined' && Notification.permission === 'granted') {
            try {
              new Notification(`ক্বালবে সালীম · ${labels[k]} নামাজের সময়`, {
                body: 'অজু করে প্রশান্ত হৃদয়ে নামাজ আদায় করুন।',
                icon: '/pwa-192x192.png',
              });
            } catch {
              // Browser notification restriction
            }
          }
        }
      });
    };
    const id = window.setInterval(check, 30000);
    return () => window.clearInterval(id);
  }, [vault.reminders]);

  const handleToggleNamaz = useCallback((key: NamazKey) => {
    playClickSound('toggle');
    const today = getTodayKey();
    setVault((prev) => {
      const current = prev.namazByDate[today] || emptyNamazLog();
      return {
        ...prev,
        namazByDate: {
          ...prev.namazByDate,
          [today]: {
            ...current,
            [key]: !current[key],
          },
        },
      };
    });
  }, []);

  const handleIncrementZikr = useCallback((zikrId: string, target: number) => {
    const today = getTodayKey();
    setVault((prev) => {
      const dayMap = prev.zikrDoneByDate[today] || {};
      const current = dayMap[zikrId] || 0;
      const next = current >= target ? 0 : current + 1;
      playClickSound(next === target ? 'complete' : 'tasbih');
      return {
        ...prev,
        zikrDoneByDate: {
          ...prev.zikrDoneByDate,
          [today]: {
            ...dayMap,
            [zikrId]: next,
          },
        },
      };
    });
  }, []);

  const handleNightlyCheckIn = useCallback((status: 'won' | 'trying') => {
    const today = getTodayKey();
    setVault((prev) => ({
      ...prev,
      nightlyCheckIns: {
        ...prev.nightlyCheckIns,
        [today]: { date: today, status, timestamp: Date.now() },
      },
    }));
  }, []);

  const handleResetStreak = useCallback(() => {
    setVault((prev) => {
      const elapsedDays = Math.floor((Date.now() - prev.streakStartMs) / 86400000);
      return {
        ...prev,
        bestStreakDays: Math.max(prev.bestStreakDays, elapsedDays),
        streakStartMs: Date.now(),
      };
    });
  }, []);

  const handleTaqwaVictory = useCallback(() => {
    setVault((prev) => ({
      ...prev,
      taqwaVictories: prev.taqwaVictories + 1,
    }));
  }, []);

  const handleSaveDiary = useCallback(async (entry: DiaryEntry) => {
    const updated = await saveDiaryEntry(entry);
    setDiaryEntries(updated);
  }, []);

  const handleDeleteDiary = useCallback(async (id: string) => {
    const updated = await deleteDiaryEntry(id);
    setDiaryEntries(updated);
  }, []);

  if (locked && vault.pinHash) {
    return (
      <AppLockScreen
        pinHash={vault.pinHash}
        biometricEnabled={vault.biometricEnabled}
        onUnlock={() => setLocked(false)}
      />
    );
  }

  const navItems: {
    id: MainTab;
    labelBn: string;
    mobileLabelBn: string;
    icon: React.ComponentType<{ className?: string }>;
  }[] = [
    { id: 'home', labelBn: getUiText(langCode, 'navHome'), mobileLabelBn: getUiText(langCode, 'navHome'), icon: Home },
    { id: 'library', labelBn: getUiText(langCode, 'navLibrary'), mobileLabelBn: getUiText(langCode, 'navLibrary'), icon: BookOpen },
    { id: 'knowledge', labelBn: getUiText(langCode, 'navKnowledge'), mobileLabelBn: getUiText(langCode, 'navKnowledge'), icon: LibraryBig },
    { id: 'namaz', labelBn: getUiText(langCode, 'navNamaz'), mobileLabelBn: getUiText(langCode, 'navNamaz'), icon: MoonStar },
    { id: 'akhirah', labelBn: getUiText(langCode, 'navAkhirah'), mobileLabelBn: getUiText(langCode, 'navAkhirah'), icon: Scroll },
    { id: 'diary', labelBn: getUiText(langCode, 'navDiary'), mobileLabelBn: getUiText(langCode, 'navDiary'), icon: BookHeart },
  ];

  const handleSelectTab = (tab: MainTab) => {
    playClickSound('click');
    setActiveTab(tab);
    try {
      if (tab !== activeTab) {
        window.history.pushState({ tab }, '');
      }
    } catch {
      // Ignore history restriction
    }
  };

  return (
    <div className="qs-canvas-light relative min-h-screen text-[#0B2545] transition-colors duration-200 dark:text-[#F4F9FF]">
      <IslamicPatternBackdrop />

      {/* Top Bar Contract: Brand — Nav Links — Action */}
      <header className="sticky top-0 z-30 border-b border-[#C7DFF0] bg-white/90 backdrop-blur-md dark:border-[#1E3F66] dark:bg-[#07192E]/90">
        <div className="mx-auto flex h-14 max-w-6xl items-center justify-between gap-4 px-4 sm:px-6">
          <button
            type="button"
            onClick={() => handleSelectTab('home')}
            className="flex shrink-0 cursor-pointer items-center gap-2.5 whitespace-nowrap text-left"
          >
            <img
              src="/pwa-512x512.png"
              alt="Qalbe Salim Logo"
              className="h-9 w-9 rounded-full object-cover ring-1 ring-[#0284C7]/40"
            />
            <span className="font-display text-base font-bold tracking-tight text-[#0B2545] dark:text-white">
              {getUiText(langCode, 'brand')}
            </span>
          </button>

          <nav className="hidden items-center gap-5 md:flex" aria-label="মূল নেভিগেশন">
            {navItems.map((item) => {
              const active = activeTab === item.id;
              return (
                <button
                  key={item.id}
                  type="button"
                  onClick={() => handleSelectTab(item.id)}
                  className={`cursor-pointer whitespace-nowrap shrink-0 border-b-2 py-1 text-sm font-semibold transition-colors ${
                    active
                      ? 'border-[#0284C7] text-[#0369A1] dark:border-cyan-400 dark:text-cyan-300'
                      : 'border-transparent text-[#446380] hover:text-[#0369A1] dark:text-[#A8C4E0] dark:hover:text-white'
                  }`}
                >
                  {item.labelBn}
                </button>
              );
            })}
          </nav>

          <div className="flex shrink-0 items-center gap-2">
            <button
              type="button"
              onClick={() => setLangModalOpen(true)}
              className="inline-flex min-h-[40px] cursor-pointer items-center gap-1.5 rounded-xl border border-[#C2DCF0] bg-[#EFF8FF] px-3 text-xs font-bold text-[#0B2545] transition-colors hover:bg-[#E1F1FD] dark:border-[#1E4068] dark:bg-[#0D2340] dark:text-cyan-200 dark:hover:bg-[#143256]"
              aria-label="ভাষা পরিবর্তন করুন"
            >
              <Globe className="h-4 w-4 text-[#0284C7] dark:text-cyan-300" />
              <span>{langCode.toUpperCase()}</span>
            </button>
            <PWAInstallButton />
            <button
              type="button"
              onClick={() => {
                const next = !soundOn;
                setSoundOn(next);
                setSoundEnabled(next);
                if (next) playClickSound('toggle');
              }}
              className="flex min-h-[40px] min-w-[40px] cursor-pointer items-center justify-center rounded-2xl border border-[#CBE0F5] bg-[#F3F8FF] text-[#0891B2] transition-colors hover:bg-[#E5F1FE] dark:border-[#1E3D6A] dark:bg-[#0D213D] dark:text-cyan-300 dark:hover:bg-[#143056]"
              aria-label={soundOn ? 'ক্লিক সাউন্ড বন্ধ করুন' : 'ক্লিক সাউন্ড চালু করুন'}
            >
              {soundOn ? <Volume2 className="h-4 w-4" /> : <VolumeX className="h-4 w-4" />}
            </button>
            <button
              type="button"
              onClick={() => {
                playClickSound('toggle');
                setIsDark((d) => !d);
              }}
              className="flex min-h-[40px] min-w-[40px] cursor-pointer items-center justify-center rounded-2xl border border-[#CBE0F5] bg-[#F3F8FF] text-[#1D4ED8] transition-colors hover:bg-[#E5F1FE] dark:border-[#1E3D6A] dark:bg-[#0D213D] dark:text-cyan-300 dark:hover:bg-[#143056]"
              aria-label={isDark ? 'লাইট মোড চালু করুন' : 'ডার্ক মোড চালু করুন'}
            >
              {isDark ? <Sun className="h-4 w-4" /> : <Moon className="h-4 w-4" />}
            </button>
          </div>
        </div>
      </header>

      {/* Main Content */}
      <main className="relative z-10 mx-auto max-w-6xl px-4 pb-24 pt-6 sm:px-6 md:pb-12">
        {activeTab === 'home' && (
          <HomeView
            langCode={langCode}
            vault={vault}
            onOpenTaqwaShield={() => {
              playClickSound('click');
              setTaqwaOpen(true);
            }}
            onOpenQibla={() => {
              playClickSound('click');
              setQiblaOpen(true);
            }}
            onToggleNamaz={handleToggleNamaz}
            onNightlyCheckIn={handleNightlyCheckIn}
            onResetStreak={handleResetStreak}
            onNavigateTab={handleSelectTab}
            onOpenKnowledgeCategory={(cat, articleId) => {
              setKnowledgeCategory(cat);
              setKnowledgeArticleId(articleId || null);
              handleSelectTab('knowledge');
            }}
          />
        )}

        {activeTab === 'library' && <LibraryView />}

        {activeTab === 'knowledge' && (
          <KnowledgeHubView
            initialCategory={knowledgeCategory}
            initialArticleId={knowledgeArticleId}
          />
        )}

        {activeTab === 'family' && <FamilySunnahView />}

        {activeTab === 'namaz' && (
          <NamazZikrView
            vault={vault}
            onToggleNamaz={handleToggleNamaz}
            onIncrementZikr={handleIncrementZikr}
            onTasbihTap={() => {
              playClickSound('tasbih');
              setVault((prev) => ({ ...prev, tasbihCount: prev.tasbihCount + 1 }));
            }}
            onTasbihReset={() => {
              playClickSound('click');
              setVault((prev) => ({ ...prev, tasbihCount: 0 }));
            }}
            onTasbihPresetChange={(idx) => {
              playClickSound('click');
              setVault((prev) => ({ ...prev, tasbihPresetIndex: idx, tasbihCount: 0 }));
            }}
            onUpdateReminders={(enabled, times) => {
              playClickSound('toggle');
              setVault((prev) => ({ ...prev, reminders: { enabled, times } }));
            }}
            onOpenQibla={() => {
              playClickSound('click');
              setQiblaOpen(true);
            }}
          />
        )}

        {activeTab === 'diary' && (
          <DiaryDuaView
            vault={vault}
            diaryEntries={diaryEntries}
            onSaveDiary={handleSaveDiary}
            onDeleteDiary={handleDeleteDiary}
            onUpdateSecurity={(pinHash, biometricEnabled, biometricCredentialId) =>
              setVault((prev) => ({
                ...prev,
                pinHash,
                biometricEnabled,
                biometricCredentialId,
              }))
            }
            onRestoreBackup={async (restoredVault, restoredEntries) => {
              setVault(restoredVault);
              for (const entry of restoredEntries) {
                await handleSaveDiary(entry);
              }
            }}
            onLockNow={() => setLocked(true)}
            onOpenFlutterCode={() => setFlutterModalOpen(true)}
          />
        )}

        {activeTab === 'akhirah' && <AkhirahView />}

        {/* Quiet Footer */}
        <footer className="mt-12 flex flex-wrap items-center justify-between gap-3 border-t border-[#DCE8F5] pt-5 text-xs text-[#54708C] dark:border-[#183154] dark:text-[#8FB0D2]">
          <span>
            Qalbe Salim v3.4.32 QS (Code 33) · প্রশান্ত হৃদয়ের সঙ্গী · org.nayagram.qalbesalim · সম্পূর্ণ অফলাইন ও বিজ্ঞাপনমুক্ত
          </span>
          <button
            type="button"
            onClick={() => setFlutterModalOpen(true)}
            className="inline-flex cursor-pointer items-center gap-1.5 font-bold text-[#1D4ED8] hover:underline dark:text-cyan-300"
          >
            <Code2 className="h-3.5 w-3.5" />
            Java + JS + Python + Flutter কোড
          </button>
        </footer>
      </main>

      {/* Mobile Bottom Navigation Bar (Thumb-Zone Anchor) */}
      <nav
        className="fixed bottom-0 left-0 right-0 z-30 border-t border-[#CEE1F6] bg-white/95 backdrop-blur-md pb-safe dark:border-[#1B3763] dark:bg-[#07152C]/95 md:hidden"
        aria-label="মোবাইল নেভিগেশন"
      >
        <div className="grid h-16 grid-cols-6 items-center">
          {navItems.map((item) => {
            const Icon = item.icon;
            const active = activeTab === item.id;
            return (
              <button
                key={item.id}
                type="button"
                onClick={() => handleSelectTab(item.id)}
                className={`flex min-h-[48px] flex-col items-center justify-center gap-1 transition-colors ${
                  active
                    ? 'text-[#1D4ED8] dark:text-cyan-300'
                    : 'text-[#5A7692] dark:text-[#8CA9C7]'
                }`}
              >
                <Icon className="h-5 w-5" />
                <span className="text-[10px] font-bold tracking-tight whitespace-nowrap">
                  {item.mobileLabelBn}
                </span>
              </button>
            );
          })}
        </div>
      </nav>

      {/* Full-Screen Taqwa Shield */}
      <TaqwaShieldModal
        open={taqwaOpen}
        onClose={() => setTaqwaOpen(false)}
        onVictory={handleTaqwaVictory}
        totalVictories={vault.taqwaVictories}
      />

      {/* Offline Qibla Compass Modal */}
      <QiblaCompassModal open={qiblaOpen} onClose={() => setQiblaOpen(false)} />

      {/* Flutter + Java + Python Code Modal */}
      <FlutterCodeModal
        open={flutterModalOpen}
        onClose={() => setFlutterModalOpen(false)}
      />

      {/* 28-Language Selector Modal */}
      <LanguagePickerModal
        open={langModalOpen}
        selectedCode={langCode}
        onSelect={(code) => {
          playClickSound('toggle');
          setLangCode(code);
        }}
        onClose={() => setLangModalOpen(false)}
      />

      <OfflineIndicator />
    </div>
  );
}
