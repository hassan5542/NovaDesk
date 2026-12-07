// NovaDesk — Copyright (C) 2026 inukaasith. GPL-3.0, see LICENSE.
// shared/sshconfig.js with an alias per device (Multi-device): `Host novadesk-<name>` blocks beside
// `Host novadesk`, each written and removed alone, the user's own lines untouched, and a `novadesk` block
// from before (its old end marker) replaced cleanly.
// Run: node shared/test/sshconfig-mesh.test.js
'use strict';

const assert = require('assert');
const fs = require('fs');
const os = require('os');
const path = require('path');

const home = fs.mkdtempSync(path.join(os.tmpdir(), 'sshconfig-mesh-'));
process.env.HOME = home;
process.env.USERPROFILE = home;
const SshConfig = require('../sshconfig.js');

const CONFIG = path.join(home, '.ssh', 'config');
const read = () => fs.readFileSync(CONFIG, 'utf8');
const hosts = () => read().split('\n').filter((l) => /^Host /.test(l)).map((l) => l.slice(5));
const host = (address) => ({ address, port: 22, user: 'me', identityFile: '/k', knownHostsFile: '/kh' });

try {
  assert.strictEqual(SshConfig.aliasFor('Ryzen9', 'x'), 'novadesk-ryzen9');
  assert.strictEqual(SshConfig.aliasFor('MacBook Air de Ortega', 'x'), 'novadesk-macbook-air-de-ortega');
  assert.strictEqual(SshConfig.aliasFor('ñandú', 'x'), 'novadesk-nandu');
  assert.strictEqual(SshConfig.aliasFor('', '62896d96-c8e7'), 'novadesk-62896d96');

  // The user's own config, and a novadesk block written by the version before (old end marker).
  fs.mkdirSync(path.dirname(CONFIG), { recursive: true });
  fs.writeFileSync(CONFIG, 'Host work\n  HostName w.example\n\n# >>> novadesk (managed by NovaDesk, do not edit)\nHost novadesk\n  HostName 10.0.0.1\n# <<< novadesk\n');
  SshConfig.setHost(host('10.0.0.2'), 'novadesk-ryzen9');
  SshConfig.setHost(host('10.0.0.3'), 'novadesk-macbook');
  assert.deepStrictEqual(hosts(), ['work', 'novadesk', 'novadesk-ryzen9', 'novadesk-macbook'], 'the old block is kept until novadesk is written');
  SshConfig.setHost(host('10.0.0.2'));
  assert.deepStrictEqual(hosts(), ['work', 'novadesk-ryzen9', 'novadesk-macbook', 'novadesk'], 'the old novadesk block replaced');
  assert.ok(!read().includes('10.0.0.1'));
  assert.match(read(), /Host novadesk-ryzen9\n  HostName 10\.0\.0\.2\n[\s\S]*HostKeyAlias novadesk-ryzen9\n/);

  // A device's block goes alone; novadesk and the user's stay.
  SshConfig.setHost(null, 'novadesk-ryzen9');
  assert.deepStrictEqual(hosts(), ['work', 'novadesk-macbook', 'novadesk']);
  SshConfig.setHost(null);
  assert.deepStrictEqual(hosts(), ['work', 'novadesk-macbook']);
  assert.ok(read().startsWith('Host work\n  HostName w.example\n'), 'the user’s lines byte for byte');

  // known_hosts lines for both names the device goes by.
  assert.strictEqual(SshConfig.knownHosts(['ssh-ed25519 AAA'], ['novadesk-macbook', 'novadesk']), 'novadesk-macbook ssh-ed25519 AAA\nnovadesk ssh-ed25519 AAA\n');
  assert.strictEqual(SshConfig.knownHosts(['ssh-ed25519 AAA']), 'novadesk ssh-ed25519 AAA\n');
  console.log('sshconfig-mesh: ok');
} finally {
  fs.rmSync(home, { recursive: true, force: true });
}
