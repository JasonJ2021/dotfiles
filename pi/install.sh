#!/bin/sh
set -eu

fail() { printf '%s\n' "$*" >&2; exit 1; }
for cmd in pi npm git tar; do command -v "$cmd" >/dev/null || fail "Install $cmd first."; done

here=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
pi_bin=$(command -v pi)
managed_node=${XDG_DATA_HOME:-"$HOME/.local/share"}/pi-node/current/bin/node
if [ -x "$managed_node" ]; then
  PATH="$(dirname -- "$managed_node"):$PATH"
  export PATH
fi
command -v node >/dev/null || fail 'Node.js 24 is required.'
node -e 'if (typeof require("node:http").setGlobalProxyFromEnv !== "function") process.exit(1)' \
  || fail 'Use a Node.js version with http.setGlobalProxyFromEnv (recent Node.js 24).'
case "$(pi --version)" in 1.7.*) ;; *) fail 'This patch has been tested with Pi 1.7.x.' ;; esac

agent_dir=${PI_CODING_AGENT_DIR:-"$HOME/.pi/agent"}
mkdir -p "$agent_dir"
agent_dir=$(CDPATH= cd -- "$agent_dir" && pwd)
export PI_CODING_AGENT_DIR="$agent_dir"
target="$agent_dir/dotfiles-pi-codex-app-server"
if [ -f "$agent_dir/settings.json" ]; then
  node - "$agent_dir/settings.json" <<'JS' || fail 'Remove the upstream package with: pi remove npm:pi-codex-app-server'
const settings = JSON.parse(require('node:fs').readFileSync(process.argv[2], 'utf8'));
if (settings.packages?.some(entry => /^npm:pi-codex-app-server(?:@|$)/.test(typeof entry === 'string' ? entry : entry.source))) process.exit(1);
JS
fi

# Resolve the host SDK for the standalone daemon as well as the in-Pi extension.
host_modules=$(node - "$pi_bin" "$(npm root -g)" <<'JS'
const fs = require('node:fs');
const path = require('node:path');
const launcher = fs.realpathSync(process.argv[2]);
const candidates = [];
for (let dir = path.dirname(launcher); dir !== path.dirname(dir); dir = path.dirname(dir)) {
  const install = path.join(dir, 'install');
  const marker = path.join(install, 'current-version');
  if (fs.existsSync(marker)) {
    const version = fs.readFileSync(marker, 'utf8').trim();
    candidates.push(path.join(install, 'releases', version, 'node_modules'));
  }
  if (path.basename(dir) === 'node_modules') candidates.push(dir);
}
candidates.push(process.argv[3]);
const packages = ['pi-ai', 'pi-coding-agent', 'pi-tui'];
const modules = candidates.find(dir => packages.every(name => fs.existsSync(path.join(dir, '@earendil-works', name, 'package.json'))));
if (!modules) { console.error('Could not locate Pi host packages. Use the standard Pi installer.'); process.exit(1); }
console.log(modules);
JS
)

stage=$(mktemp -d "$agent_dir/.dotfiles-pi-install.XXXXXX")
trap 'rm -rf -- "$stage"' EXIT
trap 'exit 1' HUP INT TERM
version=0.1.2
npm pack "pi-codex-app-server@$version" --pack-destination "$stage" --ignore-scripts --silent
tar -xzf "$stage/pi-codex-app-server-$version.tgz" -C "$stage"
package="$stage/package"
git -C "$package" apply --check "$here/pi-codex-app-server-$version.patch"
git -C "$package" apply "$here/pi-codex-app-server-$version.patch"
cp "$here/remote-proxy.js" "$here/model-preference.js" "$package/dist/"

node - "$package/package.json" <<'JS'
const fs = require('node:fs');
const file = process.argv[2];
const manifest = JSON.parse(fs.readFileSync(file, 'utf8'));
manifest.peerDependencies ??= {};
for (const name of ['pi-ai', 'pi-coding-agent', 'pi-tui']) {
  const key = '@earendil-works/' + name;
  delete manifest.dependencies[key];
  manifest.peerDependencies[key] = '*';
}
manifest.dependencies['https-proxy-agent'] = '7.0.6';
manifest.dependencies.undici = '8.12.4';
fs.writeFileSync(file, JSON.stringify(manifest, null, 2) + '\n');
JS
npm install --prefix "$package" --omit=dev --legacy-peer-deps --ignore-scripts --no-audit --no-fund
mkdir -p "$package/node_modules/@earendil-works"
for name in pi-ai pi-coding-agent pi-tui; do
  ln -s "$host_modules/@earendil-works/$name" "$package/node_modules/@earendil-works/$name"
done
node "$package/dist/cli.js" --help >/dev/null

if [ -e "$target" ]; then mv "$target" "$stage/previous"; fi
if ! mv "$package" "$target"; then
  if [ -e "$stage/previous" ]; then mv "$stage/previous" "$target"; fi
  fail 'Could not replace the local package.'
fi
if ! pi install "$target"; then
  mv "$target" "$stage/failed"
  if [ -e "$stage/previous" ]; then mv "$stage/previous" "$target"; fi
  fail 'Could not register the local package with Pi.'
fi
printf '%s\n' 'Done. In Pi: /login → OpenAI Codex, then /codex-server pair.'
