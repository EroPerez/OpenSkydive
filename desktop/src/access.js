// JavaScript for Automation. Read one request on stdin and use System Events.
ObjC.import('Foundation')
function run() {
  const data = $.NSFileHandle.fileHandleWithStandardInput.readDataToEndOfFile
  const req = JSON.parse(ObjC.unwrap($.NSString.alloc.initWithDataEncoding(data, $.NSUTF8StringEncoding)))
  const se = Application('System Events')
  const app = se.applicationProcesses.whose({frontmost:true})()[0]
  const win = app.windows[0]
  const bundle = app.bundleIdentifier().toLowerCase()
  const id = [app.unixId(),win.position().join(','),bundle,win.name(),win.size().join(',')]
  const deny = ['password','bitwarden','keepass','keychain','1password','lastpass'].concat(req.exclude.split(','))
  if (deny.some(s => s.trim() && id.join(' ').toLowerCase().includes(s.trim().toLowerCase()))) throw Error('Ventana excluida')
  if (req.identity && JSON.stringify(req.identity)!==JSON.stringify(id)) throw Error('Ventana cambiada')
  let names = []
  const calculator = bundle==='com.apple.calculator'
  if (calculator) names = '0123456789.+-×÷*/−=%'.split('').concat(['plus','minus','multiply','divide','equals','decimal','más','menos','igual'])
  else if (['com.apple.notes','com.apple.textedit'].includes(bundle)) names=['new note','bold','italic','underline','negrita','cursiva','subrayado','nueva nota','search','buscar','format','formato']
  else if (['com.apple.iwork.numbers','com.apple.iwork.keynote','com.apple.numbers','com.apple.keynote'].includes(bundle)) names=['chart','chart type','legend','bar','column','line','format','gráfico','leyenda','barras','formato','abajo','derecha']
  else if (bundle==='com.apple.systempreferences') names=['dark','auto','light','oscuro','claro','automático']
  else if (['com.apple.preview','com.apple.finder'].includes(bundle)) names=['next page','previous page','zoom in','zoom out','show sidebar','hide sidebar','acercar','alejar']
  else throw Error('Aplicación fuera de la lista permitida')
  const buttons={}, nodes={}, duplicates={}, values=[], checked=[]
  const elements=win.entireContents()
  if(elements.length>1000) throw Error('Ventana demasiado compleja')
  elements.forEach((el,i)=>{
    const role=el.role()
    if(role==='AXWebArea' || role==='AXSecureTextField') throw Error('Contenido protegido')
    if(calculator && (role==='AXStaticText'||role==='AXTextField')){
      const text=String(el.value())
      if(/^[0-9.,+−= -]{1,80}$/.test(text)) values.push(text)
    }
    if(!['AXButton','AXRadioButton','AXCheckBox','AXPopUpButton','AXMenuButton','AXMenuItem','AXTab'].includes(role)||!el.enabled()) return
    const name=String(el.name()||el.description()||'').trim().toLowerCase()
    if(!names.includes(name))return
    if(nodes[name])duplicates[name]=true
    buttons[name]=[role,el.position(),el.size(),i].join(':')
    nodes[name]=el
    if(role==='AXCheckBox' && el.value()===1)checked.push(name)
  })
  Object.keys(duplicates).forEach(k=>delete buttons[k])
  if(!Object.keys(buttons).length)throw Error('No hay controles compatibles')
  if(req.press!==undefined){
    if(!req.identity||!names.includes(req.press)||buttons[req.press]!==req.path||!app.frontmost()||win.name()!==id[3])throw Error('Destino cambiado')
    nodes[req.press].actions.byName('AXPress').perform()
    delay(0.3)
  }
  return JSON.stringify({identity:id,buttons,checked,values})
}
