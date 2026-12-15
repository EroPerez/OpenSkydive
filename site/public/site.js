const menus = document.querySelectorAll('.mast details')
document.addEventListener('click', event => {
  for (const menu of menus) {
    if (!menu.contains(event.target) || event.target.closest('a')) menu.open = false
  }
})
document.addEventListener('keydown', event => {
  if (event.key !== 'Escape') return
  for (const menu of menus) {
    if (menu.open) {
      menu.open = false
      menu.querySelector('summary').focus()
    }
  }
})

// Preserve links shared from the original single-page demo.
if (document.body.classList.contains('home') &&
    (location.hash === '#workspace' || new URLSearchParams(location.search).has('task'))) {
  location.replace('demo/' + location.search + location.hash)
}
