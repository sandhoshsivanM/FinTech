// The service worker saves at install exactly what write-precache.mjs lists, so
// a wrong list means either screens that need the network or a huge download.
import { test, expect } from 'vitest';
// @ts-expect-error plain .mjs build script, no type declarations
import { precacheLists } from './write-precache.mjs';

test('lists routes as navigated, page data and scripts; leaves fonts and logos to first use', () => {
  const { files, keep } = precacheLists([
    '/index.html', '/dashboard/index.html', '/dashboard/index.txt', '/dashboard/__next._tree.txt',
    '/_next/static/chunks/a.js', '/_next/static/chunks/a.css', '/_next/static/media/font.woff2',
    '/_next/static/chunks/a.js.map', '/banks/hdfc.png', '/og-image.jpg',
    '/build.json', '/sw.js', '/precache.json', '/instrument_master.json',
  ]);
  expect([...files].sort()).toEqual([
    '/', '/_next/static/chunks/a.css', '/_next/static/chunks/a.js',
    '/dashboard/', '/dashboard/__next._tree.txt', '/dashboard/index.txt', '/instrument_master.json',
  ].sort());
  // Every hashed file stays in the cache across installs, saved now or later.
  expect(keep).toEqual(['/_next/static/chunks/a.css', '/_next/static/chunks/a.js', '/_next/static/media/font.woff2']);
});
