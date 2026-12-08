// سيرفر وسيط لتطبيق جمهورنا على Cloudflare Workers.
// بيحط مفاتيح الـ APIs من الأسرار (Secrets) ويضيف CORS ويعمل كاش عشان نوفر الطلبات.
//   /af/...  ->  https://v3.football.api-sports.io/...   (AF_KEY)
//   /fd/...  ->  https://api.football-data.org/v4/...    (FD_KEY)

const TTL = 60; // ثواني للكاش (بيخفض استهلاك الحد اليومي كتير)

const CORS = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Methods': 'GET, OPTIONS',
  'Access-Control-Allow-Headers': '*',
};

export default {
  async fetch(request, env, ctx) {
    if (request.method === 'OPTIONS') return new Response(null, { headers: CORS });
    if (request.method !== 'GET') return new Response('Method not allowed', { status: 405, headers: CORS });

    const url = new URL(request.url);
    let target, headers;
    if (url.pathname.startsWith('/af/')) {
      target = 'https://v3.football.api-sports.io' + url.pathname.slice(3) + url.search;
      headers = { 'x-apisports-key': env.AF_KEY };
    } else if (url.pathname.startsWith('/fd/')) {
      target = 'https://api.football-data.org/v4' + url.pathname.slice(3) + url.search;
      headers = { 'X-Auth-Token': env.FD_KEY };
    } else if (url.pathname === '/news') {
      const q = url.searchParams.get('q') || '';
      target = 'https://news.google.com/rss/search?q=' + encodeURIComponent(q) + '&hl=ar&gl=EG&ceid=EG:ar';
      headers = { 'User-Agent': 'Mozilla/5.0' };
    } else {
      return new Response('gomhoorna proxy', { headers: CORS });
    }

    const cache = caches.default;
    const cacheKey = new Request(url.toString(), { method: 'GET' });
    let res = await cache.match(cacheKey);
    if (!res) {
      const up = await fetch(target, { headers });
      res = new Response(up.body, up);
      res.headers.set('Cache-Control', `public, max-age=${TTL}`);
      if (up.ok) ctx.waitUntil(cache.put(cacheKey, res.clone()));
    }
    const out = new Response(res.body, res);
    for (const [k, v] of Object.entries(CORS)) out.headers.set(k, v);
    return out;
  },
};
