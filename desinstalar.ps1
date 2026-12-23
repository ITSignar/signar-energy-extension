<#
  Signar Energy - Mesa de Ayuda: quita las políticas que instalan la extensión en Edge.
  También limpia Chrome, por si el equipo recibió una versión anterior del instalador que la ponía ahí.
  Saca solo la entrada de Signar Energy de ExtensionSettings y de ExtensionInstallForcelist;
  no toca las demás extensiones. El navegador la desinstala en el próximo refresco de políticas.
#>
param(
  [string]$EdgeBase   = 'HKLM:\SOFTWARE\Policies\Microsoft\Edge',
  [string]$ChromeBase = 'HKLM:\SOFTWARE\Policies\Google\Chrome'
)
$ErrorActionPreference = 'Stop'
$ExtId = 'injajdjomdpeglpdhikmgpalmimkghga'

$failed = $false
foreach ($base in $EdgeBase, $ChromeBase) {
  if (-not (Test-Path $base)) { continue }
  try {
    $raw = (Get-ItemProperty -Path $base -Name 'ExtensionSettings' -ErrorAction SilentlyContinue).ExtensionSettings
    if (-not [string]::IsNullOrWhiteSpace($raw)) {
      $settings = $raw | ConvertFrom-Json
      # La entrada de la extensión y las "removed" que haya creado instalar.ps1.
      $mine = @($settings.PSObject.Properties | Where-Object {
        $_.Name -eq $ExtId -or $_.Value.blocked_install_message -eq 'Signar Energy: version de prueba anterior' } |
        ForEach-Object { $_.Name })
      if ($mine.Count) {
        foreach ($id in $mine) { $settings.PSObject.Properties.Remove($id) }
        if (@($settings.PSObject.Properties).Count -eq 0) {
          Remove-ItemProperty -Path $base -Name 'ExtensionSettings'
        } else {
          $json = $settings | ConvertTo-Json -Depth 20 -Compress
          New-ItemProperty -Path $base -Name 'ExtensionSettings' -Value $json -PropertyType String -Force | Out-Null
        }
        Write-Output "Quitada de ExtensionSettings en $base"
      }
    }

    $key = Join-Path $base 'ExtensionInstallForcelist'
    if (Test-Path $key) {
      (Get-ItemProperty -Path $key).PSObject.Properties |
        Where-Object { $_.Name -match '^\d+$' -and "$($_.Value)" -like "$ExtId*" } |
        ForEach-Object {
          Remove-ItemProperty -Path $key -Name $_.Name
          Write-Output "Quitada de $key (valor $($_.Name))"
        }
    }
  } catch {
    Write-Output "ERROR en $base : $($_.Exception.Message)"
    $failed = $true
  }
}
if ($failed) { exit 1 } else { exit 0 }
