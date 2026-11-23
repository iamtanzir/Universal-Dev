/* Universal Dev — background service worker / event page.
 * Handles context-menu capture and the toolbar badge.
 * Chrome/Edge/Brave/Opera use MV3 service workers; Firefox uses an event page
 * with the same API surface, so this file runs unchanged in both.
 */
importScripts('ud-api.js');

const { api, store } = self.UDApi;

const STORAGE_KEY = 'ud_notes_v1';
const MENU_SELECTION = 'ud-save-selection';
const MENU_PAGE = 'ud-save-page';

const uid = () =>
  (globalThis.crypto && crypto.randomUUID)
    ? crypto.randomUUID()
    : 'n_' + Date.now().toString(36) + Math.random().toString(36).slice(2, 8);

async function getNotes() {
  const data = await store.get([STORAGE_KEY]);
  return Array.isArray(data[STORAGE_KEY]) ? data[STORAGE_KEY] : [];
}

async function setBadge() {
  const notes = await getNotes();
  const pending = notes.filter((n) => !n.done).length;
  await api.action.setBadgeBackgroundColor({ color: '#4f46e5' });
  await api.action.setBadgeText({ text: pending > 0 ? String(pending) : '' });
}

async function addNote(text, source) {
  const clean = String(text || '').trim();
  if (!clean) return;
  const notes = await getNotes();
  notes.unshift({
    id: uid(),
    text: clean.slice(0, 2000),
    done: false,
    createdAt: new Date().toISOString(),
    source: source || null,
  });
  await store.set({ [STORAGE_KEY]: notes.slice(0, 5000) });
  await setBadge();
}

function buildMenus() {
  api.contextMenus.removeAll(() => {
    api.contextMenus.create({
      id: MENU_SELECTION,
      title: 'Universal Dev-এ সেভ করো: "%s"',
      contexts: ['selection'],
    });
    api.contextMenus.create({
      id: MENU_PAGE,
      title: 'Universal Dev-এ এই পেজ সেভ করো',
      contexts: ['page'],
    });
  });
}

api.runtime.onInstalled.addListener(async () => {
  buildMenus();
  await setBadge();
});

api.runtime.onStartup.addListener(setBadge);

api.contextMenus.onClicked.addListener(async (info, tab) => {
  const source = tab
    ? { url: tab.url || '', title: tab.title || '' }
    : null;

  if (info.menuItemId === MENU_SELECTION) {
    await addNote(info.selectionText, source);
  } else if (info.menuItemId === MENU_PAGE) {
    await addNote(
      (tab && tab.title ? tab.title + '\n' : '') + (tab && tab.url ? tab.url : ''),
      source
    );
  }
});

api.storage.onChanged.addListener((changes, area) => {
  if (area === 'local' && changes[STORAGE_KEY]) setBadge();
});
