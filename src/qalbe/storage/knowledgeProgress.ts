const PROGRESS_KEY = 'qalbe_salim_knowledge_progress_v1';

export interface KnowledgeProgressState {
  readArticleIds: string[];
  bookmarkedArticleIds: string[];
  readAkhirahIds: string[];
  lastReadTitleBn: string | null;
  lastReadTimestamp: number | null;
}

const DEFAULT_PROGRESS: KnowledgeProgressState = {
  readArticleIds: [],
  bookmarkedArticleIds: [],
  readAkhirahIds: [],
  lastReadTitleBn: null,
  lastReadTimestamp: null,
};

export function loadKnowledgeProgress(): KnowledgeProgressState {
  try {
    const raw = localStorage.getItem(PROGRESS_KEY);
    if (!raw) return DEFAULT_PROGRESS;
    const parsed = JSON.parse(raw) as Partial<KnowledgeProgressState>;
    return {
      readArticleIds: Array.isArray(parsed.readArticleIds) ? parsed.readArticleIds : [],
      bookmarkedArticleIds: Array.isArray(parsed.bookmarkedArticleIds)
        ? parsed.bookmarkedArticleIds
        : [],
      readAkhirahIds: Array.isArray(parsed.readAkhirahIds) ? parsed.readAkhirahIds : [],
      lastReadTitleBn: typeof parsed.lastReadTitleBn === 'string' ? parsed.lastReadTitleBn : null,
      lastReadTimestamp:
        typeof parsed.lastReadTimestamp === 'number' ? parsed.lastReadTimestamp : null,
    };
  } catch {
    return DEFAULT_PROGRESS;
  }
}

export function saveKnowledgeProgress(state: KnowledgeProgressState): void {
  try {
    localStorage.setItem(PROGRESS_KEY, JSON.stringify(state));
  } catch {
    // Ignore storage quota errors
  }
}

export function markArticleRead(id: string, titleBn: string): KnowledgeProgressState {
  const prev = loadKnowledgeProgress();
  const nextIds = prev.readArticleIds.includes(id)
    ? prev.readArticleIds
    : [...prev.readArticleIds, id];
  const next: KnowledgeProgressState = {
    ...prev,
    readArticleIds: nextIds,
    lastReadTitleBn: titleBn,
    lastReadTimestamp: Date.now(),
  };
  saveKnowledgeProgress(next);
  return next;
}

export function toggleArticleBookmark(id: string): KnowledgeProgressState {
  const prev = loadKnowledgeProgress();
  const exists = prev.bookmarkedArticleIds.includes(id);
  const next: KnowledgeProgressState = {
    ...prev,
    bookmarkedArticleIds: exists
      ? prev.bookmarkedArticleIds.filter((item) => item !== id)
      : [...prev.bookmarkedArticleIds, id],
  };
  saveKnowledgeProgress(next);
  return next;
}

export function markAkhirahRead(id: string, titleBn: string): KnowledgeProgressState {
  const prev = loadKnowledgeProgress();
  const nextIds = prev.readAkhirahIds.includes(id)
    ? prev.readAkhirahIds
    : [...prev.readAkhirahIds, id];
  const next: KnowledgeProgressState = {
    ...prev,
    readAkhirahIds: nextIds,
    lastReadTitleBn: titleBn,
    lastReadTimestamp: Date.now(),
  };
  saveKnowledgeProgress(next);
  return next;
}
