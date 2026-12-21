/**
 * Universal Dev - Cloudflare Worker entry.
 *
 * Serves the Flutter web build (native + web output, never web-only) as static
 * assets through the ASSETS binding, with:
 *   - SPA fallback to index.html for extension-less paths
 *   - security headers
 *
 * Deploy: see docs/DEPLOY_CLOUDFLARE.md
 */
export default {
  async fetch(request, env) {
    const url = new URL(request.url);
    const assetResponse = await env.ASSETS.fetch(request);

    let response = assetResponse;
    if (assetResponse.status === 404 && !url.pathname.includes('.')) {
      const indexUrl = new URL('/', url);
      response = await env.ASSETS.fetch(new Request(indexUrl, request));
    }

    const headers = new Headers(response.headers);
    headers.set('X-Content-Type-Options', 'nosniff');
    headers.set('Referrer-Policy', 'strict-origin-when-cross-origin');
    headers.set('Permissions-Policy', 'camera=(), microphone=(), geolocation=()');
    headers.set('X-Frame-Options', 'DENY');

    return new Response(response.body, {
      status: response.status,
      statusText: response.statusText,
      headers,
    });
  },
};
