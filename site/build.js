import { createHash } from 'node:crypto'
import { copyFileSync, cpSync, mkdirSync, readFileSync, rmSync, writeFileSync } from 'node:fs'
import { parseHTML } from 'linkedom'
import { copy } from './content.js'

const origin = 'https://openskydive.run'
const github = 'https://github.com/UllrAI/OpenSkydive'
const pages = 'https://ullrai.github.io/OpenSkydive'
const read = file => readFileSync(file, 'utf8')
const english = parseHTML(read('../docs/index.html')).document
const locales = [...english.querySelectorAll('.languages a')].map(a => ({
  path: new URL(a.getAttribute('href'), origin).pathname,
  lang: a.lang,
  name: a.textContent
}))
const tasks = ['chart', 'theme', 'mail']
const paths = { home: '', demo: 'demo/', compare: 'openai-skydive/' }
const urls = []

function versionAssets(html, root) {
  const localAsset = /((?:href|src)="(?:\.\.\/|\/)?)([\w.-]+\.(?:css|js))(?:\?v=[\da-f]+)?"/g
  return html.replace(localAsset, (_, prefix, file) => {
    const hash = createHash('sha256').update(readFileSync(root + '/' + file)).digest('hex').slice(0, 12)
    return `${prefix}${file}?v=${hash}"`
  })
}

// GitHub Pages serves the checked-in HTML, including relative paths for offline use.
for (const {path} of locales) {
  const file = '../docs' + path + 'index.html'
  const html = read(file)
  const versioned = versionAssets(html, '../docs')
  if (versioned !== html) writeFileSync(file, versioned)
}

rmSync('dist', {recursive: true, force: true})
cpSync('public', 'dist', {recursive: true})
mkdirSync('dist/assets')
for (const asset of ['icon.svg', 'icon.webp', 'icon-dark.webp', 'harbor.webp', 'openskydive-social.jpg', 'guide.webp']) {
  copyFileSync('../docs/assets/' + asset, 'dist/assets/' + asset)
}
const font = 'node_modules/@fontsource-variable/inter'
for (const subset of ['latin', 'latin-ext', 'vietnamese', 'cyrillic']) {
  copyFileSync(`${font}/files/inter-${subset}-wght-normal.woff2`, `dist/inter-${subset}.woff2`)
}
copyFileSync(font + '/LICENSE', 'dist/inter-license.txt')
copyFileSync('../docs/analytics.js', 'dist/analytics.js')
writeFileSync('dist/404.html', versionAssets(read('dist/404.html'), 'dist'))

// Keep one implementation of the simulator for the offline file, Pages and the new site.
writeFileSync('dist/prototype.css', read('../docs/prototype.css').replaceAll('assets/ridge.webp', '/sky.webp'))
writeFileSync('dist/prototype.js', read('../docs/prototype.js').replaceAll("'assets/", "'/assets/"))
const simulator = [...english.querySelectorAll('.toolbar, #workspace, .follow')]
  .map(node => node.outerHTML).join('\n').replaceAll('src="assets/', 'src="/assets/')

const logo = `<svg viewBox="15 12 100 100" aria-hidden="true" width="36" height="36" fill="currentColor">
  <path d="M19 88C53 66 46 34 104 20C76 37 73 79 19 88Z"/>
  <path d="M19 94C69 89 79 52 110 48C90 63 89 95 19 94Z"/>
  <path fill="#ff773d" d="M26 99C65 101 80 87 103 78C105 77 106 79 104 81C85 103 60 109 26 99Z"/>
</svg>`
const githubIcon = `<svg viewBox="0 0 24 24" aria-hidden="true" width="21" height="21">
  <path fill="currentColor" stroke="none" d="M12 .9a11.1 11.1 0 0 0-3.51 21.63c.55.1.76-.24.76-.54l-.02-2.07c-3.09.66-3.74-1.31-3.74-1.31-.5-1.28-1.23-1.62-1.23-1.62-1.01-.69.08-.68.08-.68 1.12.08 1.71 1.14 1.71 1.14 1 1.72 2.62 1.22 3.25.93.1-.72.4-1.21.71-1.49-2.46-.28-5.05-1.23-5.05-5.49 0-1.21.43-2.2 1.14-2.98-.12-.28-.49-1.41.11-2.94 0 0 .93-.29 3.05 1.14a10.6 10.6 0 0 1 5.55 0c2.12-1.43 3.05-1.14 3.05-1.14.6 1.53.23 2.66.11 2.94.71.78 1.14 1.77 1.14 2.98 0 4.27-2.6 5.21-5.07 5.48.4.35.75 1.02.75 2.06l-.01 3.05c0 .3.2.64.76.53A11.1 11.1 0 0 0 12 .9Z"/>
</svg>`
const play = '<svg width="16" height="16" viewBox="0 0 16 16" aria-hidden="true"><path fill="currentColor" d="M3 2.8a1.2 1.2 0 0 1 1.8-1l9 5.2a1.2 1.2 0 0 1 0 2l-9 5.2a1.2 1.2 0 0 1-1.8-1z"/></svg>'
const star = '<svg width="19" height="19" viewBox="0 0 24 24" aria-hidden="true"><path fill="none" stroke="currentColor" stroke-width="2" stroke-linejoin="round" d="m12 2 3.1 6.5 7.1 1-5.1 5 1.2 7.1-6.3-3.4-6.3 3.4 1.2-7.1-5.1-5 7.1-1Z"/></svg>'
const translateIcon = english.querySelector('.languages svg').outerHTML
const menu = '<svg width="22" height="22" viewBox="0 0 22 22" aria-hidden="true"><path stroke="currentColor" stroke-width="2" d="M2 5h18M2 11h18M2 17h18"/></svg>'

function header(locale, page, ui, docs, event) {
  const {path, name} = locale
  const links = `
    <a href="${path}demo/" ${page === 'demo' ? 'aria-current="page"' : event('demo-open')}>${ui.demo}</a>
    <a href="${path}openai-skydive/" ${page === 'compare' ? 'aria-current="page"' : ''}>${ui.compare}</a>
    <a href="${path}#faq">${ui.faq}</a>
    <a href="${docs.href}">${docs.textContent} ↗</a>`
  return `<header class="mast">
    <a class="brand" dir="ltr" href="${path}">${logo}OpenSkydive</a>
    <nav class="desktop">${links}</nav>
    <div class="tools">
      <details class="picker">
        <summary aria-label="${name}">${translateIcon}<span>${name}</span></summary>
        <div class="popover">${locales.map(l => `<a dir="auto" lang="${l.lang}" hreflang="${l.lang}" href="${l.path}${paths[page]}" ${l === locale ? 'aria-current="page"' : ''}>${l.name}</a>`).join('')}</div>
      </details>
      <a class="repo" href="${github}" aria-label="GitHub" ${event('source-open')}>${githubIcon}</a>
      <details class="mobile"><summary aria-label="${ui.demo} · ${ui.compare} · ${ui.faq}">${menu}</summary><nav class="popover">${links}</nav></details>
    </div>
  </header>`
}

function renderPage(locale, page) {
  const {lang, path} = locale
  const ui = copy[path.split('/')[1] || 'en']
  const doc = parseHTML(read('../docs' + path + 'index.html')).document
  const url = origin + path + paths[page]
  const schema = JSON.parse(doc.querySelector('[type="application/ld+json"]').textContent)
  const docs = doc.querySelector('header nav > a')
  const questions = [...doc.querySelectorAll('.info section')]
  const comparison = questions.shift()
  const demo = path + paths.demo
  const compare = path + paths.compare
  const event = name => `data-umami-event="${name}" data-umami-event-page="${page}" data-umami-event-language="${lang}"`
  const demoButton = `<a class="cta" href="${demo}" ${event('demo-open')}>${play}${ui.tryDemo}</a>`
  const preview = doc.querySelector('.mac-preview')
  const macButton = `<a class="cta mac-preview" href="${preview.href}" ${event('release-open')}>${preview.textContent}</a>`
  const nav = header(locale, page, ui, docs, event)
  const compareTitle = comparison.querySelector('h2').textContent
  const source = doc.querySelector('.source-summary')
  const sourceTitle = source.parentElement.querySelector('h2').textContent
  const guideLinks = `<div class="guide-links">
    <a href="${compare}">${ui.compareLink}</a>
    <a href="${compare}#source">${ui.code}</a>
  </div>`
  const faq = questions.map(original => {
    const section = original.cloneNode(true)
    const title = section.querySelector('h2')
    title.remove()
    if (section.querySelector('.source-summary')) {
      section.insertAdjacentHTML('beforeend', `<p><a href="${compare}#source">${ui.build}</a></p>`)
    }
    for (const link of section.querySelectorAll('a[href^="../?task="]')) {
      link.href = demo + link.getAttribute('href').slice(3)
    }
    return `<details><summary>${title.textContent}</summary><div>${section.innerHTML}</div></details>`
  }).join('')
  let title = `OpenSkydive | ${ui.pitch}${lang === 'en' ? ' for Mac' : ''}`
  let description = `OpenSkydive · ${ui.pitch} — ${doc.querySelector('.native-intro').textContent} ${ui.rows[0][3]}`
  let body
  if (page === 'home') {
    body = `<div class="sky">
      ${nav}
      <div class="hero">
        ${doc.querySelector('.native-label').outerHTML}
        <h1><span class="wordmark" dir="ltr">OpenSkydive</span> <span class="positioning">${ui.pitch}</span></h1>
        ${doc.querySelector('.native-intro').outerHTML}
        <div class="buttons">
          <a class="cta" href="${github}" ${event('github-star-click')}>${star}${ui.star}</a>
          ${demoButton}
        </div>
        <div class="requirements"><a class="mac-preview" href="${preview.href}" ${event('release-open')}>${preview.textContent}</a> <span dir="ltr">Apple silicon · macOS 14+</span></div>
      </div>
    </div>
    <main>
      <section class="native wrap">
        <h2><img src="/assets/icon.webp" alt="" width="52" height="52"> ${ui.columns[2]}</h2>
        <dl>${ui.rows.map(([name, , , detail]) =>
          `<div><dt>${name}</dt><dd>${detail}</dd></div>`).join('')}</dl>
        ${guideLinks}
      </section>
      <section class="showcase wrap">
        <h2>${ui.heading}</h2>
        <p>${ui.intro}</p>
        <div class="scenarios">${ui.tasks.map(([name, detail], i) => `
          <a href="${demo}?task=${tasks[i]}#workspace" ${event('demo-open')}>
            <div class="spot ${tasks[i]}"></div>
            <h3>${name} <span aria-hidden="true">${lang === 'ar' ? '←' : '→'}</span></h3>
            <p>${detail}</p>
          </a>`).join('')}
        </div>
      </section>
      <section id="faq" class="wrap faq">
        <h2>${ui.question}</h2>
        <div><details><summary>${compareTitle}</summary>
          <div>${comparison.querySelector('p').outerHTML}<a href="${compare}">${ui.compare} →</a></div>
        </details>${faq}</div>
      </section>
    </main>`
  } else if (page === 'demo') {
    title = `OpenSkydive ${ui.demo} | ${ui.heading}`
    description = ui.intro + ' ' + ui.tasks.map(([name]) => name).join(' · ')
    body = `${nav}<main class="wrap interior">
      <h1>${ui.heading}</h1><p>${ui.guide}</p>
      <div class="simulator" lang="en" dir="ltr">${simulator}</div>
      <section class="instructions"><h2>${ui.demo} · OpenSkydive</h2>
        ${ui.tasks.map(([name, detail], i) => `<p><a href="?task=${tasks[i]}#workspace">${name}</a> · ${detail}</p>`).join('')}
        ${guideLinks}
        ${macButton}
      </section>
    </main>`
  } else {
    title = `${ui.comparisonTitle} | OpenSkydive`
    description = ui.comparisonIntro
    const install = questions.find(q => q.querySelector('[href$="/PRD.md"]'))
    const [featureLabel, browser, native] = ui.columns
    const labels = ['OpenAI Skydive', 'OpenSkydive · ' + browser, 'OpenSkydive · ' + native]
    const rows = [
      [ui.platform, 'macOS', ui.browser, 'Apple silicon · macOS 14+'],
      [ui.setup, ui.chatGPT, `<a href="${demo}" ${event('demo-open')}>${ui.webStart}</a>`, ui.macStart],
      ...ui.rows,
      [ui.service, 'ChatGPT', ui.noModel, 'OpenRouter API'],
      [ui.license, '—', 'Apache 2.0', 'Apache 2.0']
    ]
    const version = preview.href.split('/').pop()
    body = `${nav}<main class="wrap interior article">
      <div class="byline"><a href="${path}">OpenSkydive</a> · UllrAI · <bdi>${version}</bdi> · <time datetime="2026-12-16">2026-12-16</time></div>
      <h1>${compareTitle}</h1>
      <p class="choice">${ui.choice}</p>
      <nav class="guide-links"><a href="#features">${ui.compare}</a><a href="#chart">${ui.tasks[0][0]}</a><a href="#source">${ui.code}</a><a href="#build">${ui.build}</a></nav>
      <h2 id="features">${ui.compare}</h2>
      <table aria-labelledby="features">
        <thead><tr>${[featureLabel, ...labels].map(label => `<th scope="col">${label}</th>`).join('')}</tr></thead>
        <tbody>${rows.map(([feature, ...values]) => `
          <tr><th scope="row">${feature}</th>${values.map((value, i) => `<td data-label="${labels[i]}">${value}</td>`).join('')}</tr>`).join('')}</tbody>
      </table>
      <div class="references">
        <a href="https://openai.com/index/meet-skydive/">OpenAI Skydive ↗</a>
        <a href="https://help.openai.com/en/articles/20001745-using-skydive-on-your-mac">${ui.official} ↗</a>
        ${comparison.querySelector(':scope > a').outerHTML}
      </div>
      <h2 id="chart">${ui.chartTitle}</h2>
      <div class="examples">
        <figure>
          <video src="/chart.mp4" poster="/assets/guide.webp" width="1120" height="640" muted playsinline controls preload="none" aria-label="${ui.tasks[0][0]}" aria-describedby="chart-detail"></video>
          <figcaption id="chart-detail"><a href="${demo}?task=chart#workspace" ${event('demo-open')}>${browser} →</a> ${ui.tasks[0][1]}</figcaption>
        </figure>
        <figure>
          <img src="/native${lang === 'zh-Hans' ? '-zh' : ''}.webp" width="1280" height="880" loading="lazy" alt="${native} · ${ui.tasks[0][0]}">
          <figcaption><strong>${native}</strong> ${ui.practice}</figcaption>
        </figure>
      </div>
      <section id="source">
        <h2>${sourceTitle}</h2>
        ${source.outerHTML}
        <div class="guide-links">
          <a href="${github}/tree/main/Sources/OpenSkydive" ${event('source-open')}>SwiftUI ↗</a>
          <a href="${github}/blob/main/docs/prototype.js" ${event('source-open')}>JavaScript ↗</a>
          <a href="${preview.href}" ${event('release-open')}>${ui.releases} ↗</a>
        </div>
      </section>
      <h2 id="build">${ui.build}</h2>
      ${install.querySelector('p').outerHTML}
      <p>${ui.steps}</p>
      <pre dir="ltr"><code>git clone ${github}.git
cd OpenSkydive
swift test
Scripts/package-app.sh
open Build/OpenSkydive.app</code></pre>
      <p>${ui.permissions}</p>
      <a href="${install.querySelector('[href*="/docs/mac.md"]').href}">${ui.buildGuide} ↗</a>
      <div class="buttons">${macButton}${demoButton}</div>
    </main>`
  }

  Object.assign(schema, {url, name: title, description, inLanguage: lang})
  if (page !== 'home') {
    schema.breadcrumb = {
      '@type': 'BreadcrumbList',
      itemListElement: ['OpenSkydive', ui[page]].map((name, index) => ({
        '@type': 'ListItem', position: index + 1, name, item: index ? url : origin + path
      }))
    }
  }
  const escape = text => text.replaceAll('&', '&amp;').replaceAll('"', '&quot;').replaceAll('<', '&lt;')
  const html = `<!doctype html>
<html lang="${lang}" dir="${lang === 'ar' ? 'rtl' : 'ltr'}">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>${escape(title)}</title>
  <meta name="description" content="${escape(description)}">
  <link rel="canonical" href="${url}">
  ${[...locales, {lang:'x-default', path:'/'}].map(l => `<link rel="alternate" hreflang="${l.lang}" href="${origin}${l.path}${paths[page]}">`).join('\n  ')}
  <link rel="icon" href="/assets/icon.svg" type="image/svg+xml">
  <link rel="preload" href="/inter-latin.woff2" as="font" type="font/woff2" crossorigin>
  ${page === 'home' ? '<link rel="preload" as="image" href="/sky.webp" media="(min-width: 741px)"><link rel="preload" as="image" href="/sky-portrait.webp" media="(max-width: 740px)">' : ''}
  <meta property="og:type" content="website">
  <meta property="og:site_name" content="OpenSkydive">
  <meta property="og:url" content="${url}">
  <meta property="og:title" content="${escape(title)}">
  <meta property="og:description" content="${escape(description)}">
  <meta property="og:image" content="${origin}/assets/openskydive-social.jpg">
  <meta property="og:image:width" content="1280">
  <meta property="og:image:height" content="640">
  <meta property="og:image:alt" content="${escape(doc.querySelector('[property="og:image:alt"]').content)}">
  <meta name="twitter:card" content="summary_large_image">
  <script type="application/ld+json">${JSON.stringify(schema).replaceAll('<','\\u003c')}</script>
  ${page === 'demo' ? '<link rel="stylesheet" href="/prototype.css"><script defer src="/prototype.js"></script>' : ''}
  <link rel="stylesheet" href="/site.css">
  ${page === 'home' ? '<link rel="stylesheet" href="/flight.css">' : ''}
  <script defer src="/site.js"></script>
  ${page === 'home' ? '<script defer src="/flight.js"></script>' : ''}
  <script defer src="/analytics.js"></script>
  <script async src="https://pagead2.googlesyndication.com/pagead/js/adsbygoogle.js?client=ca-pub-6240926964927016" crossorigin="anonymous"></script>
</head>
<body class="${page}">
  ${body}
  <footer class="foot"><div class="wrap">
    <a class="brand" dir="ltr" href="${path}">${logo}OpenSkydive</a>
    <nav>
      <a href="${compare}">${ui.compare}</a>
      <a href="${docs.href}">${docs.textContent}</a>
      <a href="${github}" ${event('source-open')}>${ui.source} ↗</a>
      <a href="${pages}${path}">GitHub Pages ↗</a>
    </nav>
    <div class="legal">${doc.querySelector('footer span').innerHTML} · <a href="${github}/blob/main/LICENSE">Apache 2.0</a></div>
  </div></footer>
</body>
</html>`
  const dir = 'dist' + path + paths[page]
  mkdirSync(dir, {recursive: true})
  writeFileSync(dir + 'index.html', versionAssets(html, 'dist'))
  urls.push(url)
}

for (const locale of locales) {
  for (const page of Object.keys(paths)) renderPage(locale, page)
}
writeFileSync('dist/robots.txt', `User-agent: *\nAllow: /\n\nSitemap: ${origin}/sitemap.xml\n`)
writeFileSync('dist/sitemap.xml', `<?xml version="1.0" encoding="UTF-8"?>
<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">
${urls.map(url => `  <url><loc>${url}</loc></url>`).join('\n')}
</urlset>\n`)
