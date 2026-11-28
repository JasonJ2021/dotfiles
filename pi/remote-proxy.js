import { setGlobalProxyFromEnv } from 'node:http';
import { HttpsProxyAgent } from 'https-proxy-agent';
import { fetch as proxyFetch, ProxyAgent } from 'undici';

const proxy = process.env.PI_CODEX_PROXY?.trim();
let dispatcher;
let socketAgent;

export function remoteFetch(url, options) {
  if (!proxy) return fetch(url, options);
  dispatcher ??= new ProxyAgent(proxy);
  return proxyFetch(url, { ...options, dispatcher });
}

export function remoteWebSocketAgent() {
  if (proxy) return socketAgent ??= new HttpsProxyAgent(proxy);
}

export function configureDaemonProxy() {
  if (!proxy) return;
  setGlobalProxyFromEnv({
    HTTP_PROXY: proxy,
    HTTPS_PROXY: proxy,
    NO_PROXY: ['localhost', '127.0.0.1', '::1', '[::1]', process.env.NO_PROXY ?? process.env.no_proxy]
      .filter(Boolean).join(','),
  });
}
