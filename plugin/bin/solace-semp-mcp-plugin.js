#!/usr/bin/env node
// Prints the plugin root directory so users can use it with:
//   cc --plugin-dir "$(solace-semp-mcp-plugin)"
const path = require('path');
process.stdout.write(path.resolve(__dirname, '..') + '\n');
