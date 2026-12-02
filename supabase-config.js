(function (root) {
  const fallback = {
    url: 'https://ydxkcyupysqxaygyzmpt.supabase.co',
    publishableKey: 'sb_publishable_EASJfr-bhkqMZBnxex0ByQ_o_LWvMNQ'
  };
  const config = root.HOMELY_SUPABASE_CONFIG || fallback;
  root.HOMELY_SUPABASE_CONFIG = Object.freeze({
    url: typeof config.url === 'string' ? config.url.trim() : '',
    publishableKey: typeof config.publishableKey === 'string' ? config.publishableKey.trim() : ''
  });
})(window);
