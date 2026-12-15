const {hostname, pathname, protocol} = location
const pages = hostname === 'ullrai.github.io' && pathname.startsWith('/OpenSkydive/')
if (protocol === 'https:' && (pages || hostname === 'openskydive.run' || hostname === 'www.openskydive.run')) {
  const tracker = document.createElement('script')
  tracker.src = 'https://track.pixmiller.com/script.js'
  tracker.dataset.websiteId = '950bbe32-2808-4d0f-9823-dc2d0ab6865b'
  tracker.dataset.excludeSearch = 'true'
  tracker.dataset.excludeHash = 'true'
  tracker.dataset.doNotTrack = 'true'
  document.head.append(tracker)
}
