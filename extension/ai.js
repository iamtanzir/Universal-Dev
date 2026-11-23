/* Universal Dev — Chrome Built-in AI shim.
 *
 * Wraps the Chrome AI APIs (Prompt, Summarizer, Translator, LanguageDetector)
 * behind one tiny surface so popup.js stays readable.
 *
 * Supports BOTH the modern global classes (Chrome 138+) and the legacy
 * `window.ai.*` origin-trial surface, and degrades gracefully when no AI
 * runtime is available (Firefox, Safari, older Chrome).
 *
 * References:
 *   https://developer.chrome.com/docs/extensions/ai/build-with-ai
 *   https://developer.chrome.com/docs/ai/built-in
 */
(function (global) {
  'use strict';

  const g = global;

  function pick(name) {
    // Modern surface: global class (e.g. globalThis.LanguageModel)
    if (typeof g[name] !== 'undefined' && g[name] !== null) return g[name];
    // Legacy origin-trial surface: window.ai.languageModel
    if (g.ai && typeof g.ai[name.charAt(0).toLowerCase() + name.slice(1)] !== 'undefined') {
      return g.ai[name.charAt(0).toLowerCase() + name.slice(1)];
    }
    return null;
  }

  const LanguageModel = pick('LanguageModel');
  const Summarizer = pick('Summarizer');
  const Translator = pick('Translator');
  const LanguageDetector = pick('LanguageDetector');

  const SUPPORTED = {
    prompt: !!LanguageModel,
    summarize: !!Summarizer,
    translate: !!Translator,
    detect: !!LanguageDetector,
  };

  async function availability(api, options) {
    if (!api || typeof api.availability !== 'function') return 'unavailable';
    try {
      return await api.availability(options || {});
    } catch (e) {
      return 'unavailable';
    }
  }

  async function createSession(systemPrompt, onDownload) {
    if (!LanguageModel) throw new Error('Prompt API not available');
    const opts = {
      systemPrompt: systemPrompt || 'You are a concise, helpful assistant.',
    };
    if (onDownload) {
      opts.monitor = (m) => {
        m.addEventListener('downloadprogress', (e) => {
          try { onDownload(e.loaded, e.total); } catch (_) {}
        });
      };
    }
    return LanguageModel.create(opts);
  }

  async function prompt(text, systemPrompt, onDownload) {
    const session = await createSession(systemPrompt, onDownload);
    try {
      return await session.prompt(text);
    } finally {
      try { session.destroy(); } catch (_) {}
    }
  }

  async function* promptStream(text, systemPrompt, onDownload) {
    const session = await createSession(systemPrompt, onDownload);
    try {
      const stream = session.promptStreaming(text);
      for await (const chunk of stream) yield chunk;
    } finally {
      try { session.destroy(); } catch (_) {}
    }
  }

  async function summarize(text, type, length) {
    if (!Summarizer) throw new Error('Summarizer API not available');
    const avail = await availability(Summarizer, {});
    if (avail === 'unavailable') throw new Error('Summarizer unavailable');
    const s = await Summarizer.create({
      type: type || 'key-points',
      format: 'markdown',
      length: length || 'medium',
    });
    try {
      return await s.summarize(text);
    } finally {
      try { s.destroy(); } catch (_) {}
    }
  }

  async function translate(text, sourceLanguage, targetLanguage) {
    if (!Translator) throw new Error('Translator API not available');
    const avail = await availability(Translator, { sourceLanguage, targetLanguage });
    if (avail === 'unavailable') throw new Error('Translator unavailable for this pair');
    const t = await Translator.create({ sourceLanguage, targetLanguage });
    try {
      return await t.translate(text);
    } finally {
      try { t.destroy(); } catch (_) {}
    }
  }

  async function detectLanguage(text) {
    if (!LanguageDetector) throw new Error('Language Detector not available');
    const d = await LanguageDetector.create();
    try {
      const results = await d.detect(text);
      return Array.isArray(results) ? results : [];
    } finally {
      try { d.destroy(); } catch (_) {}
    }
  }

  global.UDAI = {
    SUPPORTED,
    availability,
    prompt,
    promptStream,
    summarize,
    translate,
    detectLanguage,
    LanguageModel,
    Summarizer,
    Translator,
    LanguageDetector,
  };
})(typeof globalThis !== 'undefined' ? globalThis : this);
