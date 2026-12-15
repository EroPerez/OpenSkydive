const el = id => document.getElementById(id)
const systemTheme = window.matchMedia('(prefers-color-scheme: dark)')
const tasks = {
  chart: ['Where can I change the chart type?', 'Change the chart type here.'],
  theme: ['Where is dark mode?', 'Choose Dark in Appearance.'],
  mail: ['Email Maya the plan from Notes.', 'Use the three selected lines from Notes?']
}
const speeds = {Deliberate: 5600, Balanced: 3600, Fast: 1800}
let task, phase, timer, voice = true, lastEscape = 0
let resumeStep

function expand(open) {
  el('orb').hidden = el('status').hidden = open
  el('input').hidden = el('mode').hidden = !open
  el('submit').hidden = !open || !el('input').value.trim()
  el('session').classList.toggle('expanded', open)
  if (open) el('input').focus({preventScroll: true})
}

function setVoice(on) {
  voice = on
  el('mode').setAttribute('aria-pressed', on)
  el('mode').setAttribute('aria-label', on ? 'Disconnect voice' : 'Connect voice')
  el('input').placeholder = on ? 'Talk or type' : 'Control computer'
  expand(!on)
}

function minimize(hidden) {
  if (hidden) {
    takeover()
    if (phase === 'review') stop()
  }
  el('session').hidden = hidden
  el('restore').hidden = !hidden
  if (!hidden && !voice) expand(true)
}

function setDark(on) {
  el('workspace').classList.toggle('dark', on)
  el('dark').setAttribute('aria-pressed', on)
  el('light').setAttribute('aria-pressed', !on)
  el('session-icon').src = on ? 'assets/icon-dark.webp' : 'assets/icon.webp'
}

function display(state, request, answer, actions) {
  clearTimeout(timer)
  phase = state
  el('request').textContent = request
  el('answer').textContent = answer
  el('workspace').classList.toggle('pointing', state === 'guide' && task !== 'mail')
  el('workspace').dataset.task = task
  el('workspace').dataset.phase = state
  el('reply').hidden = false
  el('clear').hidden = state !== 'guide' || task === 'mail'
  el('decision').hidden = state !== 'review'
  el('status').textContent = state === 'working' ? 'Working' : state === 'paused' ? 'Paused' : 'Listening'
  if (state !== 'ended') el('draft').hidden = task !== 'mail' || state === 'guide'
  if (state !== 'paused' && el('session').hidden) minimize(false)
  if (voice && !el('input').value && document.activeElement !== el('input')) expand(false)
  el('actions').replaceChildren(...actions.map(([label, run], index) => {
    const button = document.createElement('button')
    button.textContent = label
    if (index === 0) button.className = 'primary'
    button.onclick = run
    return button
  }))
}

function select(next) {
  task = next
  for (const button of document.querySelectorAll('[data-task]')) {
    button.setAttribute('aria-pressed', button.dataset.task === task)
  }
  el('chart').hidden = task !== 'chart'
  el('appearance').hidden = task !== 'theme'
  el('note').hidden = task !== 'mail'
  el('plot').className = ''
  el('input').value = ''
  el('submit').hidden = true
  lastEscape = 0
  const start = {
    chart: ['Use bars and move the legend below', startChart],
    theme: ['Turn on dark mode', () => appearance(true)],
    mail: ['Draft in Mail', () => draft(false)]
  }
  const actions = [start[task]]
  if (task !== 'mail') actions.push(['Clear pointer', clearPointer])
  display('guide', ...tasks[task], actions)
}

function clearPointer() {
  el('reply').hidden = true
  el('workspace').classList.remove('pointing')
  const toggle = el('actions').lastElementChild
  toggle.textContent = 'Show pointer'
  toggle.onclick = () => select(task)
}

function complete(message) {
  display('ended', el('request').textContent, message, [['Try again', () => select(task)]])
  el('answer').focus({preventScroll: true})
}

function stop() {
  if (phase === 'ended') return
  complete('Task stopped.')
}

function takeover() {
  if (phase !== 'working') return
  display('paused', el('request').textContent, 'Paused. You have control.', [['Resume', resumeStep]])
}

function runStep(request, answer, next, correction) {
  resumeStep = () => runStep(request, answer, next, correction)
  display('working', request, answer, [correction, ['Take over', takeover]])
  timer = setTimeout(next, speeds[el('speed').value])
}

function startChart() {
  el('plot').className = 'bar'
  runStep('Use bars and move the legend below.', 'The bars are in place. Moving the legend…',
    () => moveLegend(false), ['Put the legend on the right', () => moveLegend(true)])
}

function moveLegend(right) {
  el('plot').className = right ? 'bar right' : 'bar below'
  display('changed', right ? 'Actually, put the legend on the right.' : 'Put the legend below.',
    right ? 'The legend is now on the right.' : 'The legend is now below the bars.',
    [[right ? 'Move it below' : 'Put the legend on the right', () => moveLegend(!right)], ['Start over', () => select(task)]])
}

function appearance(dark) {
  el('theme').value = dark ? 'dark' : 'light'
  setDark(dark)
  display('changed', dark ? 'Turn on dark mode.' : 'Switch back to light.',
    dark ? 'Dark appearance is on.' : 'Light appearance is on.',
    [[dark ? 'Switch back to light' : 'Turn on dark mode', () => appearance(!dark)], ['Show pointer', () => select(task)]])
}

function draft(short) {
  const brief = 'See you at Pier 7 at sunrise. Please bring the light meter and both cameras, fully charged.'
  el('body').textContent = brief + (short ? '' : ' We’ll photograph the pier and the reflections.')
  const revise = ['Just the time and gear', () => draft(true)]
  if (!short) {
    runStep(tasks.mail[0], 'Notes → Mail · Preparing the message…', () => review(false), revise)
  } else review(true)
}

function review(short) {
  const actions = []
  if (!short) actions.push(['Just the time and gear', () => draft(true)])
  else actions.push(['Include the shot list', () => draft(false)])
  display('review', short ? 'Just the meeting time and gear.' : tasks.mail[0], 'Send to Maya?', actions)
}

function command(text) {
  if (/^(stop|cancel)$/i.test(text)) return stop()
  if (phase === 'paused' && /^resume$/i.test(text)) return resumeStep()
  if (/^(clear|clear pointer)$/i.test(text) && !el('clear').hidden) return clearPointer()
  if (/where|show me|show pointer/i.test(text)) return select(task)
  if (task === 'chart') {
    if (/right/i.test(text)) return moveLegend(true)
    if (/bar/i.test(text)) return startChart()
    if (/below|bottom/i.test(text)) return moveLegend(false)
  }
  if (task === 'theme' && /light|dark/i.test(text)) return appearance(/dark/i.test(text))
  if (task === 'mail') {
    if (/gear|time|short/i.test(text)) return draft(true)
    if (/draft/i.test(text)) return draft(false)
  }
  el('reply').hidden = false
  if (phase !== 'review') el('answer').textContent = 'Try a suggestion below the desktop.'
}

for (const button of document.querySelectorAll('[data-task]')) button.onclick = () => select(button.dataset.task)
el('restart').onclick = () => select(task)
el('mode').onclick = () => setVoice(!voice)
function syncTheme() {
  const choice = el('theme').value
  setDark(choice === 'system' ? systemTheme.matches : choice === 'dark')
}
el('theme').onchange = syncTheme
systemTheme.addEventListener('change', syncTheme)
el('dark').onclick = () => appearance(true)
el('light').onclick = () => appearance(false)
el('stop').onclick = stop
el('keep').onclick = () => complete('Draft kept.')
el('send').onclick = () => complete('Review complete.')
el('clear').onclick = clearPointer
el('chart-type').onclick = startChart
el('minimize').onclick = () => minimize(true)
el('restore').onclick = () => minimize(false)
el('input').oninput = () => { el('submit').hidden = !el('input').value.trim() }
el('input').onblur = event => {
  if (voice && !el('input').value && !el('session').contains(event.relatedTarget)) expand(false)
}

let dragStart
el('orb').onpointerdown = event => {
  dragStart = event.clientX
  el('orb').setPointerCapture(event.pointerId)
}
el('orb').onclick = event => {
  if (!event.detail || Math.abs(event.clientX - dragStart) < 8) return expand(true)
  const frame = el('workspace').getBoundingClientRect()
  const x = (event.clientX - frame.left) / frame.width
  el('session').dataset.anchor = x < 0.33 ? 'left' : x > 0.67 ? 'right' : 'center'
}
el('composer').onsubmit = event => {
  event.preventDefault()
  const text = el('input').value.trim()
  el('input').value = ''
  el('submit').hidden = true
  if (text) {
    if (voice) expand(false)
    command(text)
  }
}
for (const app of [el('target'), el('draft')]) {
  app.addEventListener('pointerdown', takeover)
  app.addEventListener('pointermove', event => {
    if (event.movementX || event.movementY) takeover()
  })
}
document.addEventListener('keydown', event => {
  if (event.isComposing || event.repeat) return
  if (event.ctrlKey && event.code === 'Space') {
    event.preventDefault()
    minimize(!el('session').hidden)
    return
  }
  if (el('session').hidden) return
  if (event.key === 'Escape') {
    if (event.target === el('input') && el('input').value) {
      el('input').value = ''
      el('submit').hidden = true
      lastEscape = 0
      return
    }
    const now = Date.now()
    if (now - lastEscape <= 1000) stop()
    lastEscape = now
  } else if (event.metaKey && event.key.toLowerCase() === 'd') {
    event.preventDefault()
    setVoice(!voice)
  } else if (event.target !== el('input') && event.key.length === 1) takeover()
})
syncTheme()
setVoice(true)
const initialTask = new URLSearchParams(location.search).get('task')
select(Object.hasOwn(tasks, initialTask) ? initialTask : 'chart')
