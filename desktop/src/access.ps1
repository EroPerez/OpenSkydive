# The script is static. Control names are looked up as data, never evaluated.
$ErrorActionPreference = 'Stop'
[Console]::InputEncoding = [Text.UTF8Encoding]::new($false)
[Console]::OutputEncoding = [Text.UTF8Encoding]::new($false)
try {
    Add-Type -AssemblyName UIAutomationClient
    Add-Type -AssemblyName UIAutomationTypes
    $req = [Console]::In.ReadToEnd() | ConvertFrom-Json
    $root = [System.Windows.Automation.AutomationElement]::RootElement
    $walker = [System.Windows.Automation.TreeWalker]::RawViewWalker
    function CurrentWindow {
        $el = [System.Windows.Automation.AutomationElement]::FocusedElement
        while ($null -ne $el) {
            $parent = $walker.GetParent($el)
            if ($null -eq $parent) { break }
            if ($parent.Equals($root)) { return $el }
            $el = $parent
        }
        throw 'Falta una ventana activa.'
    }
    $win = CurrentWindow
    $pidTarget = $win.Current.ProcessId
    $app = (Get-Process -Id $pidTarget).ProcessName.ToLowerInvariant()
    $title = $win.Current.Name
    $identity = @($pidTarget, $win.Current.NativeWindowHandle, $app, $title)
    $deny = @('password','keepass','bitwarden','1password','lastpass','credential','pinentry') + $req.exclude.Split(',')
    foreach ($word in $deny) {
        if ($word.Trim() -and ("$app $title").ToLowerInvariant().Contains($word.Trim().ToLowerInvariant())) { throw 'Ventana excluida.' }
    }
    if ($req.identity -and (($identity | ConvertTo-Json -Compress) -cne ($req.identity | ConvertTo-Json -Compress))) { throw 'Ventana cambiada.' }
    $calc = $app -in @('calculatorapp','calculator','win32calc')
    $allowed = @()
    if ($calc) {
        $allowed = @('0','1','2','3','4','5','6','7','8','9','+','-','*','/','=','%','.')
    } elseif ($app -in @('notepad','winword','onenote','wordpad','soffice.bin','excel','powerpnt')) {
        $allowed = @('bold','italic','underline','negrita','cursiva','subrayado','chart','legend','bar','column','line','leyenda','barras','formato')
    } elseif ($app -in @('acrord32','acrobat','sumatrapdf')) {
        $allowed = @('next page','previous page','zoom in','zoom out','acercar','alejar')
    } else { throw 'Aplicacion fuera de la lista permitida.' }
    $aliases = @{plusButton='+'; minusButton='-'; multiplyButton='*'; divideButton='/'; equalButton='='; decimalSeparatorButton='.'}
    $buttons = @{}; $elements = @{}; $duplicates = @{}; $values = @()
    $items = $win.FindAll([System.Windows.Automation.TreeScope]::Descendants, [System.Windows.Automation.Condition]::TrueCondition)
    if ($items.Count -gt 1500) {throw 'Ventana demasiado compleja.'}
    foreach ($el in $items) {
        $v = $el.Current
        if ($v.IsPassword) {throw 'Campo protegido.'}
        if ($v.IsOffscreen -or !$v.IsEnabled) {continue}
        $id = $v.AutomationId
        if ($calc -and $id -eq 'CalculatorResults') { $values += ($v.Name -replace '[^0-9.,+-]','') }
        if ($v.ControlType.ProgrammaticName -notin @('ControlType.Button','ControlType.MenuItem','ControlType.CheckBox','ControlType.RadioButton','ControlType.TabItem')) {continue}
        $name = $v.Name.Trim().ToLowerInvariant()
        if ($calc -and $id -match '^num([0-9])Button$') { $name=$Matches[1] }
        if ($calc -and $aliases.ContainsKey($id)) { $name=$aliases[$id] }
        if ($name -notin $allowed) {continue}
        if ($buttons.ContainsKey($name)) { $duplicates[$name]=$true }
        $buttons[$name] = $el.GetRuntimeId() -join '.'
        $elements[$name] = $el
    }
    foreach ($name in $duplicates.Keys) {$buttons.Remove($name)}
    if (!$buttons.Count) {throw 'No hay controles compatibles.'}
    if ($null -ne $req.press) {
        $key = $req.press
        if (!$req.identity -or !$buttons.ContainsKey($key) -or $buttons[$key] -cne $req.path -or !(CurrentWindow).Equals($win)) {throw 'Destino cambiado.'}
        $invoke = $elements[$key].GetCurrentPattern([System.Windows.Automation.InvokePattern]::Pattern)
        $invoke.Invoke()
        Start-Sleep -Milliseconds 300
        if (!(CurrentWindow).Equals($win)) { throw 'Ventana cambiada.' }
    }
    @{identity=$identity; buttons=$buttons; checked=@(); values=$values} | ConvertTo-Json -Depth 5 -Compress
} catch { @{error=$_.Exception.Message} | ConvertTo-Json -Compress }
