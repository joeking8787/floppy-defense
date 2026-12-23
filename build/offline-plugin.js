import { createHash } from 'node:crypto';
import { readFileSync, readdirSync, writeFileSync } from 'node:fs';
import { join, relative, sep } from 'node:path';

/** Every file the game needs offline, and a version that changes when any of them does. */
export function listOfflineFiles(folder) {
  const names = readdirSync(folder, { recursive: true, withFileTypes: true })
    .filter((entry) => entry.isFile() && entry.name !== 'sw.js')
    .map((entry) => relative(folder, join(entry.parentPath, entry.name)).split(sep).join('/'))
    .sort();
  const hash = createHash('sha256');
  for (const name of names) hash.update(name).update(readFileSync(join(folder, name)));
  return {
    version: hash.digest('hex').slice(0, 10),
    files: names.map((name) => (name === 'index.html' ? './' : `./${name}`)),
  };
}

export function offlinePlugin() {
  let folder;
  return {
    name: 'floppy-offline',
    apply: 'build',
    configResolved: (config) => {
      folder = config.build.outDir;
    },
    closeBundle: () => {
      const { version, files } = listOfflineFiles(folder);
      const template = readFileSync(new URL('./sw-template.js', import.meta.url), 'utf8');
      const code = template.replace('__VERSION__', version).replace('__FILES__', JSON.stringify(files, null, 2));
      writeFileSync(join(folder, 'sw.js'), code);
    },
  };
}
