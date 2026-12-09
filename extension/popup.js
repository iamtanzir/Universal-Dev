/* Universal Dev Inspector - runs in Chrome, Edge, Brave, Opera, Vivaldi,
 * Firefox and Safari (Safari after the Xcode conversion).
 *
 * Every browser call goes through `api`, which picks browser.* when present
 * (Firefox/Safari) and chrome.* otherwise (Chromium family).
 */
(function () {
  'use strict';

  const api = (typeof browser !== 'undefined' && browser.runtime) ? browser : chrome;

  const $ = (id) => document.getElementById(id);
  let info = null;

  function text(id, value) {
    $(id).textContent = value === undefined || value === null || value === '' ? '-' : String(value);
  }

  async function getActiveTab() {
    const tabs = await api.tabs.query({ active: true, currentWindow: true });
    return tabs && tabs[0];
  }

  async function readPageMetrics(tabId) {
    const results = await api.scripting.executeScript({
      target: { tabId },
      func: () => ({
        viewport: window.innerWidth + '×' + window.innerHeight,
        dpr: window.devicePixelRatio,
        language: navigator.language,
      }),
    });
    return (results && results[0] && results[0].result) || {};
  }

  async function load() {
    try {
      const tab = await getActiveTab();
      const metrics = tab && tab.id ? await readPageMetrics(tab.id) : {};
      info = {
        title: tab ? tab.title : '',
        url: tab ? tab.url : '',
        host: tab && tab.url ? new URL(tab.url).host : '',
        viewport: metrics.viewport || '',
        dpr: metrics.dpr || '',
        language: metrics.language || navigator.language,
        platform: navigator.platform,
        userAgent: navigator.userAgent,
      };
    } catch (e) {
      info = {
        title: document.title,
        url: '',
        host: '',
        viewport: '',
        dpr: '',
        language: navigator.language,
        platform: navigator.platform,
        userAgent: navigator.userAgent,
        error: String(e && e.message ? e.message : e),
      };
    }

    text('title', info.title);
    text('url', info.url);
    text('host', info.host);
    text('viewport', info.viewport);
    text('dpr', info.dpr);
    text('language', info.language);
    text('platform', info.platform);
    text('ua', info.userAgent);
  }

  async function copy(value) {
    try {
      await navigator.clipboard.writeText(value);
      return true;
    } catch (e) {
      return false;
    }
  }

  function flash(button, message) {
    const original = button.textContent;
    button.textContent = message;
    setTimeout(() => { button.textContent = original; }, 1200);
  }

  $('copyUrl').addEventListener('click', async (e) => {
    if (!info || !info.url) return;
    const ok = await copy(info.url);
    flash(e.currentTarget, ok ? 'Copied' : 'Failed');
  });

  $('copyAll').addEventListener('click', async (e) => {
    if (!info) return;
    const lines = [
      'title: ' + info.title,
      'url: ' + info.url,
      'host: ' + info.host,
      'viewport: ' + info.viewport,
      'dpr: ' + info.dpr,
      'language: ' + info.language,
      'platform: ' + info.platform,
      'userAgent: ' + info.userAgent,
    ];
    const ok = await copy(lines.join('\n'));
    flash(e.currentTarget, ok ? 'Copied' : 'Failed');
  });

  load();
})();
