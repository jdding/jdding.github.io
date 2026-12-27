// Shared by the homepage and RecArch. Never send a preview visit to GA.
(() => {
  const stream = document.currentScript.dataset.stream;
  if (location.origin !== 'https://jdding.github.io' || !stream || window.gtag) return;

  window.dataLayer = window.dataLayer || [];
  window.gtag = function () { window.dataLayer.push(arguments); };
  window.gtag('js', new Date());
  window.gtag('config', stream, {
    page_location: location.origin + location.pathname,
    page_referrer: document.referrer ? document.referrer.split(/[?#]/)[0] : ''
  });
  const loader = document.createElement('script');
  loader.async = true;
  loader.src = 'https://www.googletagmanager.com/gtag/js?id=' + encodeURIComponent(stream);
  document.head.append(loader);

  const section = path => /^\/recarch(\/|$)/.test(path) ? 'recarch' : 'site';
  document.addEventListener('click', event => {
    const link = event.target.closest('a[href]');
    if (!link || event.defaultPrevented) return;
    const url = new URL(link.href, location.href);
    const from = section(location.pathname);
    const to = url.origin === location.origin ? section(url.pathname)
      : url.origin === 'https://github.com' && url.pathname.startsWith('/jdding/') ? 'github' : null;
    if (!to || from === to) return;
    window.gtag('event', 'research_link', {
      direction: from + '_to_' + to,
      source_path: location.pathname,
      target_path: url.pathname
    });
  });
})();
