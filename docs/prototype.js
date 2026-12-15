const byId = id => document.getElementById(id)
const lines = [...byId('note').children].map(line => line.textContent)
const title = byId('request')
const output = byId('output')
const apply = byId('apply')
const revise = byId('revise')
const stopButton = byId('stop')
const switchWindow = byId('switch')
const reset = byId('reset')

let lastTwo = false

function showLines(container, content) {
  container.replaceChildren(...content.map(text => {
    const line = document.createElement('span')
    line.textContent = text
    return line
  }))
}

function preview() {
  title.textContent = lastTwo ? '“Only the last two.”' : '“Make this a checklist.”'
  revise.textContent = lastTwo ? 'All three lines' : 'Only the last two'
  showLines(output, lines.map((text, i) => lastTwo && i === 0 ? text : '☐ ' + text))
}

function end(heading, detail) {
  title.textContent = heading
  output.textContent = detail
  byId('note').classList.add('inactive')
  for (const button of [revise, apply, stopButton, switchWindow]) button.hidden = true
  reset.hidden = false
  title.focus({preventScroll: true})
}

revise.onclick = () => {
  lastTwo = !lastTwo
  preview()
}

apply.onclick = () => {
  showLines(byId('note'), [...output.children].map(line => line.textContent))
  end('Edit applied', lastTwo ? 'Two items added. The meeting time stayed as plain text.' : 'Three items added to the sample note.')
}

stopButton.onclick = () => end('Stopped', 'No changes made. Your selection is intact.')
switchWindow.onclick = () => end('Window changed', 'The preview expired. Nothing was written to either window.')

document.addEventListener('keydown', event => {
  if (event.key === 'Escape' && !stopButton.hidden) stopButton.click()
})

reset.onclick = () => {
  lastTwo = false
  showLines(byId('note'), lines)
  byId('note').classList.remove('inactive')
  for (const button of [revise, apply, stopButton, switchWindow]) button.hidden = false
  reset.hidden = true
  preview()
  revise.focus({preventScroll: true})
}

preview()
