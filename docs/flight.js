// Keep the original poster without JS, with data saver or with reduced motion.
const sky = document.querySelector('.sky')
const layers = new URL('flight/', document.currentScript.src)
const motion = matchMedia('(prefers-reduced-motion: no-preference)')
let controller

async function setupFlight() {
  controller?.abort()
  if (!motion.matches || navigator.connection?.saveData) return
  controller = new AbortController()
  const {signal} = controller
  const scene = document.createElement('div')
  scene.className = 'airscape'
  scene.dir = 'ltr'
  scene.setAttribute('aria-hidden', 'true')
  scene.innerHTML = `
    <img class="horizon" data-file="sky.webp" alt="">
    <img class="cloud wisp" data-file="wisp.webp" alt="">
    <img class="cloud bank" data-file="cloud.webp" alt="">
    <svg class="wake" fill="url(#vapor)">
      <defs>
        <linearGradient id="vapor" x1="0" x2="0" y1="1" y2="0">
          <stop stop-color="#ffe6c0"/>
          <stop offset=".13" stop-color="white"/>
          <stop offset=".46" stop-color="#e3f3ff" stop-opacity=".76"/>
          <stop offset="1" stop-color="white" stop-opacity="0"/>
        </linearGradient>
      </defs>
      <path/><path/>
    </svg>
    <img class="diver" data-file="diver.webp" alt="">
    <img class="cloud passing" data-file="wisp.webp" alt="">
    <img class="cloud foreground" data-file="right.webp" alt="">`
  sky.classList.add('launching')
  try {
    await Promise.all([...scene.querySelectorAll('img')].map(img => {
      img.src = new URL(img.dataset.file, layers)
      return img.decode()
    }))
  } catch {
    return
  } finally {
    sky.classList.remove('launching')
  }
  if (signal.aborted) return
  sky.prepend(scene)

  const diver = scene.querySelector('.diver')
  const streams = [...scene.querySelectorAll('.wake path')]
  const wake = []
  let width, height, span, compact
  let pan = 0, tilt = 0, fall = 0
  let x = 0, y = 0, depth = 0
  let time = 0, previous = 0, frame = 0

  function look(horizontal, vertical) {
    pan = horizontal
    tilt = vertical
    scene.style.setProperty('--pan', pan)
    scene.style.setProperty('--tilt', tilt)
  }
  function descend() {
    fall = Math.min(1, Math.max(0, window.scrollY / height))
    scene.style.setProperty('--fall', fall)
  }
  function measure() {
    width = sky.clientWidth
    height = sky.clientHeight
    compact = width <= 740
    span = compact ? Math.min(135, Math.max(88, width * .23)) : Math.min(280, width * .116)
    diver.style.width = span + 'px'
    wake.length = 0
    descend()
  }
  measure()
  const resize = new ResizeObserver(measure)
  resize.observe(sky)
  window.addEventListener('scroll', descend, {passive: true, signal})
  sky.addEventListener('pointermove', event => {
    if (event.pointerType !== 'mouse') return
    look(2 * event.clientX / width - 1, 2 * event.pageY / height - 1)
  }, {signal})
  sky.addEventListener('pointerleave', () => look(0, 0), {signal})

  function render(now) {
    const dt = previous ? Math.min((now - previous) / 1000, .06) : 0
    previous = now
    time += dt
    // Ease toward input independently of the screen refresh rate.
    const follow = 1 - Math.exp(-dt * 5)
    x += (pan - x) * follow
    y += (tilt - y) * follow
    depth += (fall - depth) * (1 - Math.exp(-dt * 8))

    const entry = Math.max(0, 1 - time / 2.1) ** 3
    const wind = Math.sin(time * 1.34) + .45 * Math.sin(time * 2.23)
    const bank = .052 * wind + .13 * (tilt - y) - .14 * entry - .16 * depth
    const scale = 1 - .36 * entry + .24 * depth + .022 * wind
    const size = span * scale
    const center = width * (compact ? .66 : width <= 1000 ? .89 : .85)
    const altitude = compact ? height - Math.min(195, Math.max(148, width * .30)) : height * .48
    const dive = compact ? depth * .27 : depth * .03 + .16 * Math.max(0, 2 * depth - 1) ** 2
    const cx = center - width * dive + span * (entry * 2.2 + x * .18 + .066 * Math.cos(time * 1.12))
    const cy = altitude + (height - altitude) * depth - entry * span * 2.4 + span * (y * .19 + .075 * wind)
    diver.style.transform = `translate3d(${cx - span / 2}px,${cy - span / 3}px,0) rotate(${bank}rad) scale(${scale})`

    // Follow the rotated boot tips. Older vapor drifts behind successive turns.
    streams.forEach((path, i) => {
      const tip = i ? .445 : .39
      const px = cx + size * (tip * Math.cos(bank) + .259 * Math.sin(bank))
      const py = cy + size * (tip * Math.sin(bank) - .259 * Math.cos(bank))
      const tail = wake[i] ??= {x: px, y: py}
      tail.x += (px - tail.x) * (1 - Math.exp(-dt * 2.6))
      tail.y += (py - tail.y) * (1 - Math.exp(-dt * 2.6))
      const reach = Math.max(100, span)
      const spread = reach * .078
      const ax = px + reach * (.32 + i * .15 + .08 * Math.sin(time * 1.6))
      const ay = py - reach * .36
      const bx = tail.x + reach * (.64 + i * .21)
      const by = tail.y - reach * 1.65
      const end = tail.x + reach * 2.65
      const top = tail.y - reach * 2.35
      path.setAttribute('d', `M${px} ${py} C${ax} ${ay} ${bx} ${by} ${end} ${top}
        L${end + spread} ${top} C${bx + spread} ${by} ${ax + 1.7} ${ay} ${px + .75} ${py + .6}Z`)
    })
    frame = requestAnimationFrame(render)
  }

  const visibility = new IntersectionObserver(([entry]) => {
    scene.classList.toggle('paused', !entry.isIntersecting)
    cancelAnimationFrame(frame)
    previous = 0
    if (entry.isIntersecting) frame = requestAnimationFrame(render)
  })
  visibility.observe(sky)
  signal.addEventListener('abort', () => {
    cancelAnimationFrame(frame)
    visibility.disconnect()
    resize.disconnect()
    scene.remove()
  })
}

motion.addEventListener('change', setupFlight)
setupFlight()
