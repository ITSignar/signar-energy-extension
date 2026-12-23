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
#>
param(
  [string]$EdgeBase   = 'HKLM:\SOFTWARE\Policies\Microsoft\Edge',
  [string]$ChromeBase = 'HKLM:\SOFTWARE\Policies\Google\Chrome'
)
$ErrorActionPreference = 'Stop'
$ExtId     = 'injajdjomdpeglpdhikmgpalmimkghga'
$UpdateUrl = 'https://itsignar.github.io/signar-energy-extension/update.xml'

$Browsers = @(
  @{ Name = 'Edge';   Base = $EdgeBase;   PinKey = 'toolbar_state'; PinValue = 'force_shown'  },
  @{ Name = 'Chrome'; Base = $ChromeBase; PinKey = 'toolbar_pin';   PinValue = 'force_pinned' }
)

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
      $($b.PinKey)      = $b.PinValue
    })
    if ($settings.PSObject.Properties[$ExtId]) { $settings.PSObject.Properties.Remove($ExtId) }
    $settings | Add-Member -MemberType NoteProperty -Name $ExtId -Value $entry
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
