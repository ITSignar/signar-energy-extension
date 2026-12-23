<#
  Signar Energy - Mesa de Ayuda: instala la extensión en Microsoft Edge y Google Chrome por política,
  anclada fija en la barra de herramientas.
  Ejecutar como SYSTEM / administrador (SCCM). Compatible con Windows PowerShell 5.1.

  Escribe dos políticas por navegador, sin tocar las extensiones que IT ya tenga configuradas:
    - ExtensionSettings: instalación forzada + URL de actualización + anclada fija.
      Es un JSON único por navegador: se lee, se agrega/actualiza solo la entrada de Signar Energy
      y se vuelve a escribir conservando el resto.
    - ExtensionInstallForcelist: respaldo; si una GPO pisa ExtensionSettings, la extensión
      se sigue instalando (sin anclar).

  Versiones anteriores:
    - Las instaladas por política tienen el mismo ID: se actualizan solas. override_update_url hace que
      busquen la actualización en la URL de la política, aunque su manifest apunte a una dirección vieja.
    - Las cargadas desde una carpeta (modo desarrollador) tienen otro ID en cada PC: se buscan en los
      perfiles de los usuarios (solo lectura) y se marcan como "removed" para que el navegador las quite.
#>
param(
  [string]$EdgeBase   = 'HKLM:\SOFTWARE\Policies\Microsoft\Edge',
  [string]$ChromeBase = 'HKLM:\SOFTWARE\Policies\Google\Chrome',
  [string]$UsersRoot  = "$env:SystemDrive\Users"
)
$ErrorActionPreference = 'Stop'
$ExtId     = 'injajdjomdpeglpdhikmgpalmimkghga'
$UpdateUrl = 'https://itsignar.github.io/signar-energy-extension/update.xml'

$Browsers = @(
  @{ Name = 'Edge';   Base = $EdgeBase;   PinKey = 'toolbar_state'; PinValue = 'force_shown';  Data = 'Microsoft\Edge\User Data' },
  @{ Name = 'Chrome'; Base = $ChromeBase; PinKey = 'toolbar_pin';   PinValue = 'force_pinned'; Data = 'Google\Chrome\User Data' }
)

# Marca para que desinstalar.ps1 reconozca las entradas "removed" creadas por este script.
$OldMark = 'Signar Energy: version de prueba anterior'

# IDs de copias de Signar Energy cargadas desde una carpeta (location 4 = "Cargar desempaquetada").
function Get-SignarUnpackedId([string]$DataDir) {
  Add-Type -AssemblyName System.Web.Extensions
  $js = New-Object System.Web.Script.Serialization.JavaScriptSerializer
  $js.MaxJsonLength = [int]::MaxValue; $js.RecursionLimit = 1000
  $ids = @()
  foreach ($file in 'Secure Preferences', 'Preferences') {
    foreach ($pref in @(Get-ChildItem "$UsersRoot\*\AppData\Local\$DataDir\*\$file" -Force -ErrorAction SilentlyContinue)) {
      try {
        $list = $js.DeserializeObject([IO.File]::ReadAllText($pref.FullName))['extensions']['settings']
        foreach ($id in $list.Keys) {
          $x = $list[$id]
          if ($id -eq $ExtId -or $x['location'] -ne 4) { continue }
          $manifest = Join-Path "$($x['path'])" 'manifest.json'
          if (-not (Test-Path -LiteralPath $manifest)) { continue }
          $m = [IO.File]::ReadAllText($manifest)
          if ($m -match '"name"\s*:\s*"[^"]*Signar' -and $m -match 'signarenergy\.service-now\.com') { $ids += $id }
        }
      } catch { }  # perfil sin extensiones o ilegible: se saltea
    }
  }
  $ids | Select-Object -Unique
}

$failed = $false
foreach ($b in $Browsers) {
  $base = $b.Base
  try {
    if (-not (Test-Path $base)) { New-Item -Path $base -Force | Out-Null }

    # --- ExtensionSettings (JSON) ---
    $raw = (Get-ItemProperty -Path $base -Name 'ExtensionSettings' -ErrorAction SilentlyContinue).ExtensionSettings
    if ([string]::IsNullOrWhiteSpace($raw)) {
      $settings = New-Object PSObject
    } else {
      # Si el JSON existente es inválido, no se toca (para no borrar la configuración de IT).
      $settings = $raw | ConvertFrom-Json
    }
    $entry = New-Object PSObject -Property ([ordered]@{
      installation_mode = 'force_installed'
      update_url        = $UpdateUrl
      override_update_url = $true
      $($b.PinKey)      = $b.PinValue
    })
    if ($settings.PSObject.Properties[$ExtId]) { $settings.PSObject.Properties.Remove($ExtId) }
    $settings | Add-Member -MemberType NoteProperty -Name $ExtId -Value $entry
    foreach ($old in @(Get-SignarUnpackedId $b.Data)) {
      if ($settings.PSObject.Properties[$old]) { $settings.PSObject.Properties.Remove($old) }
      $settings | Add-Member -MemberType NoteProperty -Name $old -Value (New-Object PSObject -Property ([ordered]@{
        installation_mode = 'removed'; blocked_install_message = $OldMark }))
      Write-Output "$($b.Name): version anterior cargada desde carpeta, se quita ($old)"
    }
    $json = $settings | ConvertTo-Json -Depth 20 -Compress
    New-ItemProperty -Path $base -Name 'ExtensionSettings' -Value $json -PropertyType String -Force | Out-Null
    Write-Output "$($b.Name): ExtensionSettings actualizada (anclada fija)"

    # --- ExtensionInstallForcelist (respaldo) ---
    $key = Join-Path $base 'ExtensionInstallForcelist'
    $value = "$ExtId;$UpdateUrl"
    if (-not (Test-Path $key)) { New-Item -Path $key -Force | Out-Null }
    $props = (Get-ItemProperty -Path $key).PSObject.Properties | Where-Object { $_.Name -match '^\d+$' }
    $existing = $props | Where-Object { "$($_.Value)" -like "$ExtId*" } | Select-Object -First 1
    if ($existing) {
      Set-ItemProperty -Path $key -Name $existing.Name -Value $value
      Write-Output "$($b.Name): ExtensionInstallForcelist actualizada (valor $($existing.Name))"
    } else {
      $used = @($props | ForEach-Object { [int]$_.Name })
      $n = 1; while ($used -contains $n) { $n++ }
      New-ItemProperty -Path $key -Name "$n" -Value $value -PropertyType String -Force | Out-Null
      Write-Output "$($b.Name): ExtensionInstallForcelist agregada (valor $n)"
    }
  } catch {
    Write-Output "$($b.Name): ERROR $($_.Exception.Message)"
    $failed = $true
  }
}
if ($failed) { exit 1 } else { exit 0 }
