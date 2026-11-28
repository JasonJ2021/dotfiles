import { randomUUID } from 'node:crypto';
import { readFileSync, renameSync, rmSync, writeFileSync } from 'node:fs';
import { join } from 'node:path';

function readJson(path) {
  try {
    return JSON.parse(readFileSync(path, 'utf8'));
  } catch {
    return undefined;
  }
}

export class ModelPreference {
  constructor(config) {
    this.file = join(config.paths.home, 'last-model.json');
    this.settings = join(config.piAgentDir, 'settings.json');
  }

  preferredKeys() {
    const last = readJson(this.file)?.model;
    const settings = readJson(this.settings);
    const provider = settings?.defaultProvider;
    const model = settings?.defaultModel;
    const configured = typeof provider === 'string' && typeof model === 'string'
      ? `${encodeURIComponent(provider)}/${encodeURIComponent(model)}` : undefined;
    return [typeof last === 'string' ? last : undefined, configured];
  }

  remember(model) {
    if (readJson(this.file)?.model === model) return;
    const temporary = `${this.file}.${randomUUID()}.tmp`;
    try {
      writeFileSync(temporary, `${JSON.stringify({ model })}\n`, { mode: 0o600, flag: 'wx' });
      renameSync(temporary, this.file);
    } catch (error) {
      console.warn(`Could not save Pi Codex model preference: ${error.code ?? 'unknown error'}`);
    } finally {
      try { rmSync(temporary, { force: true }); } catch {}
    }
  }
}
