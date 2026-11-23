/* Universal Dev — Chrome Built-in AI bridge for the Flutter web build.
 *
 * Exposes `window.UniversalDevAI` with the same surface the extension uses,
 * so the Dart side can call Chrome AI without knowing its internals.
 *
 * On non-Chrome browsers / native shells this object is still created but
 * reports `supported: false` for every capability.
 */
(function () {
  'use strict';

  function pick(name) {
    if (typeof globalThis[name] !== 'undefined' && globalThis[name] !== null) {
      return globalThis[name];
    }
    if (globalThis.ai && typeof globalThis.ai[name.charAt(0).toLowerCase() + name.slice(1)] !== 'undefined') {
      return globalThis.ai[name.charAt(0).toLowerCase() + name.slice(1)];
    }
    return null;
  }

  const LanguageModel = pick('LanguageModel');
  const Summarizer = pick('Summarizer');
  const Translator = pick('Translator');
  const LanguageDetector = pick('LanguageDetector');

  async function availability(api, options) {
    if (!api || typeof api.availability !== 'function') return 'unavailable';
    try { return await api.availability(options || {}); }
    catch (e) { return 'unavailable'; }
  }

  async function createSession(systemPrompt, onDownload) {
    if (!LanguageModel) throw new Error('Prompt API not available');
    const opts = { systemPrompt: systemPrompt || 'You are a concise, helpful assistant.' };
    if (onDownload) {
      opts.monitor = (m) => m.addEventListener('downloadprogress', (e) => {
        try { onDownload(e.loaded, e.total); } catch (_) {}
      });
    }
    return LanguageModel.create(opts);
  }

  async function prompt(text, systemPrompt, onDownload) {
    const session = await createSession(systemPrompt, onDownload);
    try { return await session.prompt(text); }
    finally { try { session.destroy(); } catch (_) {} }
  }

  async function* promptStream(text, systemPrompt, onDownload) {
    const session = await createSession(systemPrompt, onDownload);
    try {
      const stream = session.promptStreaming(text);
      for await (const chunk of stream) yield chunk;
    } finally { try { session.destroy(); } catch (_) {} }
  }

  async function summarize(text) {
    if (!Summarizer) throw new Error('Summarizer not available');
    const s = await Summarizer.create({ type: 'key-points', format: 'markdown', length: 'medium' });
    try { return await s.summarize(text); }
    finally { try { s.destroy(); } catch (_) {} }
  }

  async function translate(text, sourceLanguage, targetLanguage) {
    if (!Translator) throw new Error('Translator not available');
    const t = await Translator.create({ sourceLanguage, targetLanguage });
    try { return await t.translate(text); }
    finally { try { t.destroy(); } catch (_) {} }
  }

  async function detectLanguage(text) {
    if (!LanguageDetector) throw new Error('Language Detector not available');
    const d = await LanguageDetector.create();
    try {
      const r = await d.detect(text);
      return Array.isArray(r) ? r : [];
    } finally { try { d.destroy(); } catch (_) {} }
  }

  // Expose a callback-based API that Dart can call via js_interop.
  // Streaming is delivered through an onChunk callback.
window.UniversalDevAI = {
  supportedPrompt: !!LanguageModel,
  supportedSummarize: !!Summarizer,
  supportedTranslate: !!Translator,
  supportedDetect: !!LanguageDetector,
  async prompt(text, systemPrompt) {
    return await prompt(text, systemPrompt || null, null);
  },
  promptStream(text, systemPrompt, onChunk, onDone, onError) {
    (async () => {
      try {
        const stream = promptStream(text, systemPrompt || null, null);
        for await (const chunk of stream) {
          if (onChunk) onChunk(chunk);
        }
        if (onDone) onDone();
      } catch (e) {
        if (onError) onError(String(e && e.message ? e.message : e));
      }
    })();
  },
  async summarize(text) { return await summarize(text); },
  async translate(text, sourceLanguage, targetLanguage) {
    return await translate(text, sourceLanguage, targetLanguage);
  },
  async detectLanguage(text) { return await detectLanguage(text); },
};
