(function (root) {
  const config = root.HOMELY_SUPABASE_CONFIG || {};
  root.HOMELY_SUPABASE_CONFIG = Object.freeze({
    url: typeof config.url === 'string' ? config.url.trim() : '',
    publishableKey: typeof config.publishableKey === 'string' ? config.publishableKey.trim() : ''
  });
})(window);
