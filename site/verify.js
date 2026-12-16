import assert from 'node:assert/strict'
import { createHash } from 'node:crypto'
import { existsSync, readFileSync } from 'node:fs'
import { join } from 'node:path'
import { parseHTML } from 'linkedom'
import { copy } from './content.js'

const origin = 'https://openskydive.run'
const read = file => readFileSync('dist' + file, 'utf8')
const adScript = 'https://pagead2.googlesyndication.com/pagead/js/adsbygoogle.js'
const publisher = read('/ads.txt').match(/^google\.com, (pub-\d+), DIRECT,/m)[1]
const adUrl = `${adScript}?client=ca-${publisher}`
const urls = [...read('/sitemap.xml').matchAll(/<loc>([^<]+)<\/loc>/g)].map(match => match[1])
const locales = Object.keys(copy)
const pages = new Map(urls.map(url => {
  const {pathname} = new URL(url)
  return [url, parseHTML(read(pathname + 'index.html')).document]
}))

assert.equal(pages.size, locales.length * 3)
assert.equal(pages.size, urls.length)
assert(read('/robots.txt').includes('Sitemap: ' + origin + '/sitemap.xml'))
const titles = new Set()
const descriptions = new Set()
const releases = new Set()

function checkAssets(doc, dir) {
  if (doc.querySelector('.sky')) {
    assert(doc.querySelector('link[href*="flight.css?v="]'), dir)
    if (!doc.body.classList.contains('missing')) {
      assert(doc.querySelector('.sky .hero .mac-preview'), dir)
      assert(doc.querySelector('script[src*="flight.js?v="]'), dir)
    }
  }
  const assets = doc.querySelectorAll('link[rel=stylesheet], script[src]')
  assert(doc.querySelector('link[rel=stylesheet]'), dir)
  for (const asset of assets) {
    const ref = asset.getAttribute('href') || asset.getAttribute('src')
    if (ref === adUrl) continue
    const [path, query] = ref.split('?')
    const digest = createHash('sha256').update(readFileSync(join(dir, path))).digest('hex').slice(0, 12)
    assert.equal(query, 'v=' + digest, ref)
  }
}

checkAssets(parseHTML(read('/404.html')).document, 'dist')
for (const [, file] of read('/flight.js').matchAll(/data-file="([^"]+)"/g)) {
  assert(existsSync('dist/flight/' + file), file)
}
for (const locale of locales) {
  const dir = join('../docs', locale === 'en' ? '' : locale)
  const { document } = parseHTML(readFileSync(join(dir, 'index.html'), 'utf8'))
  const home = origin + (locale === 'en' ? '/' : '/' + locale + '/')
  assert.equal(document.querySelector('header > a')?.href, home, dir)
  assert.equal(document.querySelector('.intro-links a')?.href, home, dir)
  assert(!document.querySelector('.sky, [src*="flight.js"], [href*="flight.css"]'), dir)
  assert(!document.querySelector(`script[src^="${adScript}"]`), dir)
  checkAssets(document, dir)
}
for (const [url, doc] of pages) {
  checkAssets(doc, 'dist')
  const lang = doc.documentElement.lang
  const description = doc.querySelector('meta[name=description]').content
  const schema = JSON.parse(doc.querySelector('[type="application/ld+json"]').textContent)
  const type = doc.body.className
  assert(url.startsWith(origin + '/') && url.endsWith('/'), url)
  assert(doc.title && description && lang && !doc.querySelector('meta[name=robots]'), url)
  assert.equal(doc.querySelectorAll('h1').length, 1, url)
  assert.equal(doc.documentElement.getAttribute('dir'), lang === 'ar' ? 'rtl' : 'ltr', url)
  const preview = doc.querySelector('a.mac-preview')
  assert(preview?.href.startsWith('https://github.com/UllrAI/OpenSkydive/releases/tag/v'), url)
  releases.add(preview.href)
  assert.equal(preview.dataset.umamiEvent, 'release-open', url)
  for (const link of doc.querySelectorAll('[data-umami-event]')) {
    assert.equal(link.dataset.umamiEventLanguage, lang, url)
    assert.equal(link.dataset.umamiEventPage, type, url)
  }
  if (type === 'home') {
    assert(doc.title.startsWith('OpenSkydive | '), url)
    assert(doc.querySelector('.sky'), url)
    assert(doc.querySelector('.hero .native-label').textContent.includes('NATIVE macOS'), url)
    assert(doc.querySelector('.native dl').textContent.includes('OpenRouter'), url)
    const [star, demo] = doc.querySelectorAll('.hero .buttons a')
    assert.equal(star.href, 'https://github.com/UllrAI/OpenSkydive', url)
    assert.equal(star.textContent, copy[new URL(url).pathname.split('/')[1] || 'en'].star, url)
    assert.equal(new URL(demo.href, url).href, url + 'demo/', url)
    assert.equal(doc.querySelector('.hero .requirements a'), preview, url)
    assert(doc.querySelector('h1').textContent.includes('OpenAI Skydive'), url)
    assert.equal(star.dataset.umamiEvent, 'github-star-click', url)
    assert.equal(demo.dataset.umamiEvent, 'demo-open', url)
    assert(doc.querySelector('h1').textContent.startsWith('OpenSkydive '), url)
    if (lang === 'en') assert.equal(doc.querySelector('h1 .positioning').textContent, 'An open-source alternative to OpenAI Skydive')
  }
  if (type === 'compare') {
    assert(doc.querySelector('h1').textContent.includes('OpenSkydive'), url)
    assert(doc.querySelector('h1').textContent.includes('OpenAI Skydive'), url)
    assert.equal(doc.querySelectorAll('tbody tr').length, 8, url)
    assert(doc.querySelector('#source .source-summary').textContent.includes('Apache 2.0'), url)
    assert(doc.querySelector('#source [data-umami-event="source-open"]').href.endsWith('/Sources/OpenSkydive'), url)
    assert(doc.querySelector('pre code').textContent.includes('Scripts/package-app.sh'), url)
    assert(existsSync('dist' + doc.querySelector('video').getAttribute('poster')), url)
  } else {
    const compare = new URL(type === 'home' ? 'openai-skydive/' : '../openai-skydive/', url)
    assert(doc.querySelector(`main a[href="${compare.pathname}#source"]`), url)
    assert(doc.querySelector(`main a[href="${compare.pathname}"]`), url)
  }
  assert.equal(doc.querySelector('[rel=canonical]').href, url)
  assert.equal(doc.querySelector('[property="og:url"]').content, url)
  assert.equal(doc.querySelector('[property="og:title"]').content, doc.title)
  assert.equal(doc.querySelector('[property="og:description"]').content, description)
  assert.equal(schema.name, doc.title)
  assert.equal(schema.url, url)
  assert.equal(schema.inLanguage, lang)
  assert.equal(schema.description, description)
  assert(doc.querySelector('footer a[href^="https://ullrai.github.io/OpenSkydive/"]'), url)
  assert(doc.querySelector('script[src^="/analytics.js?v="]'), url)
  const ads = doc.querySelectorAll(`script[src^="${adScript}"]`)
  assert.equal(ads.length, 1, url)
  assert.equal(ads[0].parentElement, doc.head, url)
  assert(ads[0].hasAttribute('async'), url)
  assert.equal(ads[0].getAttribute('crossorigin'), 'anonymous', url)
  assert.equal(ads[0].src, adUrl, url)
  titles.add(doc.title)
  descriptions.add(description)

  const alternatives = doc.querySelectorAll('link[hreflang]')
  assert.equal(alternatives.length, locales.length + 1, url)
  assert.equal(new Set([...alternatives].map(link => link.hreflang)).size, alternatives.length, url)
  for (const link of alternatives) {
    const target = pages.get(link.href)
    assert(target, link.href)
    assert.equal(target.body.className, type, link.href)
    assert.equal(target.documentElement.lang, link.hreflang === 'x-default' ? 'en' : link.hreflang)
    assert.equal(target.querySelector(`link[hreflang="${lang}"]`).href, url)
  }
  for (const link of doc.querySelectorAll('a, link, [src], [property="og:image"]')) {
    const target = new URL(link.getAttribute('href') || link.getAttribute('src') || link.content, url)
    if (target.origin !== origin) continue
    if (target.pathname.endsWith('/')) {
      const page = pages.get(origin + target.pathname)
      assert(page, target.href)
      if (target.hash) assert(page.getElementById(target.hash.slice(1)), target.href)
    } else assert(existsSync('dist' + target.pathname), target.href)
  }
}
assert.equal(titles.size, pages.size)
assert.equal(releases.size, 1)
assert.equal(descriptions.size, pages.size)
console.log(`Checked ${pages.size} pages across ${locales.length} languages.`)
