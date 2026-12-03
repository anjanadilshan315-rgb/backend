param([string]$ConfigPath = 'C:\xampp\mysql\bin\my.ini')
$ErrorActionPreference = 'Stop'
$resolvedConfig = (Resolve-Path -LiteralPath $ConfigPath).Path
$contents = [System.IO.File]::ReadAllText($resolvedConfig)
$serverSection = [regex]::Match($contents, '(?ms)^\[mysqld\][^\[]*')
if (-not $serverSection.Success) { throw 'The XAMPP config has no [mysqld] section.' }
$updatedSection = [regex]::Replace($serverSection.Value, '(?m)^max_allowed_packet\s*=.*$', 'max_allowed_packet=64M')
if ($updatedSection -eq $serverSection.Value -and $serverSection.Value -notmatch '(?m)^max_allowed_packet\s*=') {
  $updatedSection = $serverSection.Value.TrimEnd() + "`r`nmax_allowed_packet=64M`r`n`r`n"
}
$updatedConfig = $contents.Substring(0,$serverSection.Index) + $updatedSection + $contents.Substring($serverSection.Index+$serverSection.Length)
$backupPath = $resolvedConfig + '.wedora.bak'
if (-not (Test-Path -LiteralPath $backupPath)) { Copy-Item -LiteralPath $resolvedConfig -Destination $backupPath }
[System.IO.File]::WriteAllText($resolvedConfig,$updatedConfig,[System.Text.UTF8Encoding]::new($false))
Write-Output 'XAMPP MySQL max_allowed_packet saved as 64M; original config backed up beside my.ini.'
