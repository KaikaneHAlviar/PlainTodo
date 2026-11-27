param([int]$X, [int]$Y, [int]$Width=370, [int]$RowHeight=24, [int]$Limit=1000)
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
[System.Windows.Forms.Application]::EnableVisualStyles()
$form = New-Object Windows.Forms.Form
$form.FormBorderStyle = 'None'
$form.StartPosition = 'Manual'
$form.ShowInTaskbar = $false
$form.TopMost = $true
$form.AutoScaleMode = 'None'
$form.BackColor = [Drawing.Color]::FromArgb(53,61,60)
$form.Location = New-Object Drawing.Point($X,$Y)
$form.ClientSize = New-Object Drawing.Size($Width,$RowHeight)
$box = New-Object Windows.Forms.TextBox
$box.Multiline = $true
$box.WordWrap = $true
$box.AcceptsReturn = $false
$box.AcceptsTab = $false
$box.BorderStyle = 'None'
$box.ScrollBars = 'None'
$box.Font = New-Object Drawing.Font('Consolas',15.6,[Drawing.FontStyle]::Regular,[Drawing.GraphicsUnit]::Point)
$box.ForeColor = [Drawing.Color]::FromArgb(150,150,150)
$box.BackColor = $form.BackColor
$box.MaxLength = $Limit
$box.Dock = 'Fill'
$form.Controls.Add($box)
$area = [Windows.Forms.Screen]::FromPoint($form.Location).WorkingArea
$script:closing = $false
$script:resizing = $false
function Resize-Editor {
    if ($script:resizing) { return }
    $script:resizing = $true
    try {
        $lines = [Math]::Max(1, $box.GetLineFromCharIndex($box.TextLength) + 1)
        $lineHeight = $box.Font.Height
        $needed = [Math]::Max($RowHeight, ($lines * $lineHeight + 5))
        $maxHeight = [Math]::Max($RowHeight, $area.Height - 16)
        $height = [Math]::Min($needed, $maxHeight)
        $form.ClientSize = New-Object Drawing.Size($Width,$height)
        $top = [Math]::Max($area.Top, [Math]::Min($Y, $area.Bottom - $height))
        $form.Location = New-Object Drawing.Point($X,$top)
        if ($needed -gt $maxHeight) { $box.ScrollBars = 'Vertical' } else { $box.ScrollBars = 'None' }
    } finally { $script:resizing = $false }
}
$box.Add_TextChanged({ Resize-Editor })
$box.Add_KeyDown({
    param($sender,$e)
    if ($e.KeyCode -eq [Windows.Forms.Keys]::Enter -and -not $e.Shift) {
        $e.SuppressKeyPress = $true
        $e.Handled = $true
        $value = $box.Text.Trim()
        if ($value.Length -gt 0) {
            [IO.File]::WriteAllText((Join-Path $PSScriptRoot 'Tasks.txt.input'),$value,(New-Object Text.UTF8Encoding($false)))
        }
        $script:closing = $true
        $form.Close()
    } elseif ($e.KeyCode -eq [Windows.Forms.Keys]::Escape) {
        $e.SuppressKeyPress = $true
        $e.Handled = $true
        $script:closing = $true
        $form.Close()
    }
})
$form.Add_Shown({ $form.Activate(); $box.Focus(); Resize-Editor })
$form.Add_Deactivate({ if (-not $script:closing) { $script:closing = $true; $form.Close() } })
try { [void]$form.ShowDialog() } finally { $form.Dispose() }
