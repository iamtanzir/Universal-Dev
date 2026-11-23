/* Universal Dev — shared browser API shim.
 *
 * Chrome / Edge / Brave / Opera expose `chrome.*` with promise support (MV3).
 * Firefox exposes both `browser.*` (promise) and `chrome.*` (callback).
 * Safari Web Extensions expose `browser.*` (promise).
 *
 * Always use `api.*` from here so one codebase runs everywhere.
 */
(function (global) {
  'use strict';

  const api = (typeof global.browser !== 'undefined' && global.browser.runtime)
    ? global.browser
    : global.chrome;

  if (!api) {
    throw new Error('Universal Dev: no browser extension API found.');
  }

  /** Promise wrapper that works for both promise-native and callback APIs. */
  function call(fn, thisArg, ...args) {
    return new Promise((resolve, reject) => {
      try {
        const maybe = fn.apply(thisArg, [
          ...args,
          (result) => {
            const err = api.runtime && api.runtime.lastError;
            if (err) reject(new Error(err.message));
            else resolve(result);
          },
        ]);
        if (maybe && typeof maybe.then === 'function') {
          maybe.then(resolve, reject);
        }
      } catch (e) {
        reject(e);
      }
    });
  }

  const store = {
    async get(keys) {
      if (api.storage.local.get.length >= 2) {
        return call(api.storage.local.get, api.storage.local, keys);
      }
      return api.storage.local.get(keys);
    },
    async set(obj) {
      if (api.storage.local.set.length >= 2) {
        return call(api.storage.local.set, api.storage.local, obj);
      }
      return api.storage.local.set(obj);
    },
  };

  global.UDApi = { api, call, store };
})(typeof globalThis !== 'undefined' ? globalThis : this);
