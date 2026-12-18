const fs = require('fs');
const path = require('path');
// Support both layouts: the openwebf monorepo (webf/pubspec.yaml under the
// package parent) and this flattened repo (pubspec.yaml at the repo root).
const candidates = [
  path.resolve(__dirname, '../../webf/pubspec.yaml'),
  path.resolve(__dirname, '../../pubspec.yaml'),
];
const pubspecFile = candidates.find((file) => fs.existsSync(file));

const config = fs.readFileSync(pubspecFile, {encoding: 'utf-8'});
const regex = /version: ([\w\.\+\-]+)/;
const string = `${regex.exec(config)[1]}`;
console.log(string);