/* Universal Dev — popup logic (Notes + AI).
 * Runs unchanged in Chrome, Edge, Brave, Opera, Vivaldi, Firefox and Safari.
 * AI features use Chrome Built-in AI when available (Chrome 138+).
 */
(function () {
  'use strict';

  const { store, api } = window.UDApi;
  const AI = window.UDAI || {
    SUPPORTED: { prompt: false, summarize: false, translate: false, detect: false },
  };

  // ── shared helpers ─────────────────────────────────────────────────────────
  const $ = (id) => document.getElementById(id);
  const STORAGE_KEY = 'ud_notes_v1';
  const THEME_KEY = 'ud_theme_v1';
  const MAX_NOTES = 5000;

  const uid = () =>
    (globalThis.crypto && crypto.randomUUID)
      ? crypto.randomUUID()
      : 'n_' + Date.now().toString(36) + Math.random().toString(36).slice(2, 8);

  function fmtDate(iso) {
    const d = new Date(iso);
    if (Number.isNaN(d.getTime())) return '';
    return d.toLocaleString('bn-BD', {
      day: '2-digit', month: 'short', year: 'numeric',
      hour: '2-digit', minute: '2-digit',
    });
  }

  function toast(msg) {
    let el = document.querySelector('.ud-toast');
    if (!el) {
      el = document.createElement('div');
      el.className = 'ud-toast';
      document.body.appendChild(el);
    }
    el.textContent = msg;
    el.classList.add('show');
    clearTimeout(el._t);
    el._t = setTimeout(() => el.classList.remove('show'), 1800);
  }

  // ── tabs ───────────────────────────────────────────────────────────────────
  document.querySelectorAll('.ud-tab').forEach((btn) => {
    btn.addEventListener('click', () => {
      document.querySelectorAll('.ud-tab').forEach((b) => b.classList.remove('active'));
      document.querySelectorAll('.ud-panel').forEach((p) => p.classList.remove('active'));
      btn.classList.add('active');
      const panel = document.getElementById('tab-' + btn.dataset.tab);
      if (panel) panel.classList.add('active');
    });
  });

  // ── theme ──────────────────────────────────────────────────────────────────
  let themeMode = 'auto';
  const els = {
    theme: $('themeToggle'),
  };

  function applyTheme(mode) {
    themeMode = mode;
    const root = document.documentElement;
    if (mode === 'auto') root.removeAttribute('data-theme');
    else root.setAttribute('data-theme', mode);
    els.theme.textContent = mode === 'dark' ? '☀️' : mode === 'light' ? '🌙' : '🌗';
  }

  els.theme.addEventListener('click', async () => {
    const next = themeMode === 'auto' ? 'dark' : themeMode === 'dark' ? 'light' : 'auto';
    applyTheme(next);
    await store.set({ [THEME_KEY]: next });
  });

  // ═══════════════════════════════════════════════════════════════════════
  // NOTES
  // ═══════════════════════════════════════════════════════════════════════
  const n = {
    form: $('noteForm'),
    input: $('noteInput'),
    save: $('saveBtn'),
    grab: $('grabSelection'),
    search: $('search'),
    list: $('noteList'),
    empty: $('empty'),
    count: $('count'),
    charCount: $('charCount'),
    exportBtn: $('exportBtn'),
    clearDone: $('clearDoneBtn'),
  };

  let notes = [];
  let query = '';

  async function persistNotes() {
    if (notes.length > MAX_NOTES) notes = notes.slice(0, MAX_NOTES);
    await store.set({ [STORAGE_KEY]: notes });
  }

  async function loadNotes() {
    const data = await store.get([STORAGE_KEY, THEME_KEY]);
    notes = Array.isArray(data[STORAGE_KEY]) ? data[STORAGE_KEY] : [];
    applyTheme(data[THEME_KEY] || 'auto');
    renderNotes();
  }

  function visibleNotes() {
    const q = query.trim().toLowerCase();
    if (!q) return notes;
    return notes.filter((note) =>
      note.text.toLowerCase().includes(q) ||
      (note.source && note.source.title && note.source.title.toLowerCase().includes(q))
    );
  }

  function renderNotes() {
    const items = visibleNotes();
    n.list.textContent = '';
    n.count.textContent = String(items.length);
    n.empty.hidden = items.length > 0;
    n.empty.textContent = notes.length === 0
      ? 'এখনো কোনো নোট নেই ✨'
      : 'এই খোঁজে কিছু পাওয়া যায়নি';

    const frag = document.createDocumentFragment();
    for (const note of items) {
      const li = document.createElement('li');
      li.className = 'ud-item' + (note.done ? ' done' : '');
      li.dataset.id = note.id;

      const cb = document.createElement('input');
      cb.type = 'checkbox';
      cb.className = 'ud-check';
      cb.checked = !!note.done;
      cb.addEventListener('change', () => toggleNote(note.id));

      const body = document.createElement('div');
      body.className = 'ud-body';

      const p = document.createElement('p');
      p.className = 'ud-text';
      p.textContent = note.text;
      body.appendChild(p);

      const meta = document.createElement('p');
      meta.className = 'ud-meta';
      const time = document.createElement('span');
      time.textContent = fmtDate(note.createdAt);
      meta.appendChild(time);
      if (note.source && note.source.url) {
        const a = document.createElement('a');
        a.className = 'ud-src';
        a.href = note.source.url;
        a.target = '_blank';
        a.rel = 'noopener noreferrer';
        a.textContent = '🔗 ' + (note.source.title || new URL(note.source.url).hostname);
        meta.appendChild(a);
      }
      body.appendChild(meta);

      const del = document.createElement('button');
      del.className = 'ud-del';
      del.textContent = '✕';
      del.title = 'মুছো';
      del.addEventListener('click', () => deleteNote(note.id));

      li.append(cb, body, del);
      frag.appendChild(li);
    }
    n.list.appendChild(frag);
  }

  async function addNote(text, source) {
    const clean = String(text || '').trim();
    if (!clean) return false;
    notes.unshift({
      id: uid(),
      text: clean.slice(0, 2000),
      done: false,
      createdAt: new Date().toISOString(),
      source: source || null,
    });
    await persistNotes();
    renderNotes();
    return true;
  }

  async function toggleNote(id) {
    const note = notes.find((x) => x.id === id);
    if (!note) return;
    note.done = !note.done;
    await persistNotes();
    renderNotes();
  }

  async function deleteNote(id) {
    notes = notes.filter((x) => x.id !== id);
    await persistNotes();
    renderNotes();
    toast('মুছে ফেলা হয়েছে');
  }

  n.input.addEventListener('input', () => {
    n.charCount.textContent = `${n.input.value.length} / 2000`;
  });
  n.form.addEventListener('submit', async (e) => {
    e.preventDefault();
    if (await addNote(n.input.value)) {
      n.input.value = '';
      n.charCount.textContent = '0 / 2000';
      toast('নোট সেভ হয়েছে ✓');
    }
  });
  n.input.addEventListener('keydown', (e) => {
    if ((e.ctrlKey || e.metaKey) && e.key === 'Enter') {
      e.preventDefault();
      n.form.requestSubmit();
    }
  });
  n.grab.addEventListener('click', async () => {
    try {
      const [tab] = await api.tabs.query({ active: true, currentWindow: true });
      const [{ result }] = await api.scripting.executeScript({
        target: { tabId: tab.id },
        func: () => String(window.getSelection ? window.getSelection() : ''),
      });
      if (result && result.trim()) {
        n.input.value = (n.input.value ? n.input.value + '\n' : '') + result.trim();
        n.charCount.textContent = `${n.input.value.length} / 2000`;
        n.input.focus();
      } else {
        toast('কিছু সিলেক্ট করা নেই');
      }
    } catch (err) {
      toast('এই পেজে পড়া যাচ্ছে না');
    }
  });
  n.search.addEventListener('input', () => { query = n.search.value; renderNotes(); });
  n.exportBtn.addEventListener('click', async () => {
    const payload = {
      app: 'Universal Dev',
      version: 1,
      exportedAt: new Date().toISOString(),
      author: 'Tanzir Ahmed',
      notes,
    };
    const blob = new Blob([JSON.stringify(payload, null, 2)], { type: 'application/json' });
    const url = URL.createObjectURL(blob);
    const a = document.createElement('a');
    a.href = url;
    a.download = `universal-dev-notes-${new Date().toISOString().slice(0, 10)}.json`;
    a.click();
    setTimeout(() => URL.revokeObjectURL(url), 4000);
    toast('Export হয়েছে ✓');
  });
  n.clearDone.addEventListener('click', async () => {
    const before = notes.length;
    notes = notes.filter((x) => !x.done);
    await persistNotes();
    renderNotes();
    toast(before === notes.length ? 'সম্পন্ন কোনো নোট নেই' : `${before - notes.length}টি মুছেছে ✓`);
  });
  if (api.storage.onChanged) {
    api.storage.onChanged.addListener((changes, area) => {
      if (area === 'local' && changes[STORAGE_KEY]) {
        notes = Array.isArray(changes[STORAGE_KEY].newValue) ? changes[STORAGE_KEY].newValue : [];
        renderNotes();
      }
    });
  }

  // ═══════════════════════════════════════════════════════════════════════
  // AI
  // ═══════════════════════════════════════════════════════════════════════
  const ai = {
    status: $('aiStatus'),
    chat: $('aiChat'),
    form: $('aiForm'),
    input: $('aiInput'),
    send: $('aiSend'),
    charCount: $('aiCharCount'),
  };

  let aiBusy = false;

  function aiAppend(role, text, opts) {
    const bubble = document.createElement('div');
    bubble.className = 'ud-bubble ud-bubble-' + role;
    if (opts && opts.streaming) bubble.classList.add('streaming');
    const p = document.createElement('p');
    p.textContent = text || '';
    bubble.appendChild(p);
    ai.chat.appendChild(bubble);
    ai.chat.scrollTop = ai.chat.scrollHeight;
    return { bubble, p };
  }

  function setAiStatus(html, kind) {
    ai.status.className = 'ud-ai-status ud-ai-status-' + (kind || 'info');
    ai.status.innerHTML = html;
  }

  async function refreshAiStatus() {
    if (!AI.SUPPORTED || (!AI.SUPPORTED.prompt && !AI.SUPPORTED.summarize && !AI.SUPPORTED.translate)) {
      setAiStatus(
        '⚠️ এই ব্রাউজারে Chrome Built-in AI নেই। ' +
        'Chrome 138+ লাগবে, এবং প্রথমবার Gemini Nano ডাউনলোড হবে (~1.5GB)।',
        'warn'
      );
      return;
    }
    const parts = [];
    if (AI.SUPPORTED.prompt) parts.push('Prompt ✓');
    if (AI.SUPPORTED.summarize) parts.push('Summarizer ✓');
    if (AI.SUPPORTED.translate) parts.push('Translator ✓');
    if (AI.SUPPORTED.detect) parts.push('Language Detector ✓');
    setAiStatus('🤖 Chrome AI প্রস্তুত: ' + parts.join(' · '), 'ok');
  }

  async function getActiveTabText() {
    try {
      const [tab] = await api.tabs.query({ active: true, currentWindow: true });
      const [{ result }] = await api.scripting.executeScript({
        target: { tabId: tab.id },
        func: () => String(window.getSelection ? window.getSelection() : ''),
      });
      if (result && result.trim()) return { text: result.trim(), source: 'selection' };
      const [{ result: pageText }] = await api.scripting.executeScript({
        target: { tabId: tab.id },
        func: () => document.body ? document.body.innerText.slice(0, 8000) : '',
      });
      return { text: (pageText || '').trim(), source: 'page' };
    } catch (e) {
      return { text: '', source: 'none' };
    }
  }

  async function runAiAction(action) {
    if (aiBusy) return;
    aiBusy = true;
    try {
      const { text, source } = await getActiveTabText();
      if (!text) {
        toast('কিছু সিলেক্ট করা নেই বা পেজে টেক্সট নেই');
        return;
      }

      if (action === 'summarize-page' || action === 'summarize-selection') {
        if (!AI.SUPPORTED.summarize) {
          aiAppend('assistant', 'Summarizer API এই ব্রাউজারে নেই। Chrome 138+ লাগবে।');
          return;
        }
        const label = action === 'summarize-selection' ? 'সিলেকশন' : 'পেজ';
        aiAppend('user', `[${label} সারাংশ] ${text.slice(0, 120)}…`);
        const { bubble, p } = aiAppend('assistant', '⏳ সারাংশ বানাচ্ছি…');
        try {
          const summary = await AI.summarize(text, 'key-points', 'medium');
          p.textContent = summary || '(খালি)';
        } catch (e) {
          p.textContent = 'ব্যর্থ: ' + (e && e.message ? e.message : e);
        }
      } else if (action === 'translate-selection') {
        if (!AI.SUPPORTED.translate) {
          aiAppend('assistant', 'Translator API এই ব্রাউজারে নেই।');
          return;
        }
        aiAppend('user', `[অনুবাদ] ${text.slice(0, 120)}…`);
        const { p } = aiAppend('assistant', '⏳ অনুবাদ করছি…');
        try {
          // Detect source, default to en→bn if unknown.
          let src = 'en';
          if (AI.SUPPORTED.detect) {
            try {
              const res = await AI.detectLanguage(text);
              if (res && res.length) src = res[0].detectedLanguage || 'en';
            } catch (_) {}
          }
          const target = src === 'bn' ? 'en' : 'bn';
          const out = await AI.translate(text, src, target);
          p.textContent = out || '(খালি)';
        } catch (e) {
          p.textContent = 'ব্যর্থ: ' + (e && e.message ? e.message : e);
        }
      } else if (action === 'detect-language') {
        if (!AI.SUPPORTED.detect) {
          aiAppend('assistant', 'Language Detector API নেই।');
          return;
        }
        aiAppend('user', `[ভাষা চিনো] ${text.slice(0, 120)}…`);
        try {
          const res = await AI.detectLanguage(text);
          const lines = res.map((r) =>
            `${r.detectedLanguage} — ${(r.confidence * 100).toFixed(1)}%`
          ).join('\n');
          aiAppend('assistant', lines || 'चिनতে পারিনি');
        } catch (e) {
          aiAppend('assistant', 'ব্যর্থ: ' + (e && e.message ? e.message : e));
        }
      }
    } finally {
      aiBusy = false;
    }
  }

  document.querySelectorAll('.ud-chip').forEach((btn) => {
    btn.addEventListener('click', () => runAiAction(btn.dataset.action));
  });

  ai.input.addEventListener('input', () => {
    ai.charCount.textContent = `${ai.input.value.length} / 4000`;
  });
  ai.form.addEventListener('submit', async (e) => {
    e.preventDefault();
    const text = ai.input.value.trim();
    if (!text || aiBusy) return;
    if (!AI.SUPPORTED.prompt) {
      aiAppend('assistant', 'Prompt API এই ব্রাউজারে নেই। Chrome 138+ লাগবে।');
      return;
    }
    aiBusy = true;
    aiAppend('user', text);
    ai.input.value = '';
    ai.charCount.textContent = '0 / 4000';

    const { bubble, p } = aiAppend('assistant', '⏳ ভাবছি…', { streaming: true });
    let full = '';
    try {
      const stream = AI.promptStream(text, 'You are a helpful, concise assistant. Reply in the user\'s language.', (loaded, total) => {
        if (total) {
          p.textContent = `⏳ মডেল ডাউনলোড হচ্ছে… ${Math.round((loaded / total) * 100)}%`;
        }
      });
      for await (const chunk of stream) {
        full += chunk;
        p.textContent = full;
        ai.chat.scrollTop = ai.chat.scrollHeight;
      }
      if (!full.trim()) p.textContent = '(খালি উত্তর)';
    } catch (err) {
      p.textContent = 'ব্যর্থ: ' + (err && err.message ? err.message : err);
    } finally {
      bubble.classList.remove('streaming');
      aiBusy = false;
    }
  });
  ai.input.addEventListener('keydown', (e) => {
    if (e.key === 'Enter' && !e.shiftKey) {
      e.preventDefault();
      ai.form.requestSubmit();
    }
  });

  // ── boot ───────────────────────────────────────────────────────────────────
  (async () => {
    const data = await store.get([STORAGE_KEY, THEME_KEY]);
    notes = Array.isArray(data[STORAGE_KEY]) ? data[STORAGE_KEY] : [];
    applyTheme(data[THEME_KEY] || 'auto');
    renderNotes();
    refreshAiStatus();
    n.input.focus();
  })();

  if (api.storage.onChanged) {
    api.storage.onChanged.addListener((changes, area) => {
      if (area === 'local' && changes[STORAGE_KEY]) {
        notes = Array.isArray(changes[STORAGE_KEY].newValue) ? changes[STORAGE_KEY].newValue : [];
        renderNotes();
      }
    });
  }
})();
