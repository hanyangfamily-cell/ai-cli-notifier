#!/usr/bin/env node
const { execSync } = require('child_process');
const path = require('path');

const installScript = path.join(__dirname, '..', 'install.sh');
const args = process.argv.slice(2).map((arg) => JSON.stringify(arg)).join(' ');

try {
  execSync(`bash "${installScript}" ${args}`, { stdio: 'inherit' });
} catch (err) {
  console.error('Installation failed:', err.message);
  process.exit(1);
}
