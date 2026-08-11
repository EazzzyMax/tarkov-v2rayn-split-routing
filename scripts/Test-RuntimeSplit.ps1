[CmdletBinding()]
param(
    [string]$CountryEndpoint = 'https://ipinfo.io/country',
    [string]$ExpectedDirectCountry,
    [string]$ExpectedProxyCountry
)

$ErrorActionPreference = 'Stop'

$core = @(Get-Process -Name xray, sing-box -ErrorAction SilentlyContinue)
if ($core.Count -eq 0) {
    throw 'Xray/sing-box is not running. Start v2rayN and enable TUN first.'
}

$tun = @(Get-NetAdapter -ErrorAction SilentlyContinue | Where-Object {
    $_.Status -eq 'Up' -and ($_.Name -match 'tun' -or $_.InterfaceDescription -match 'tun')
})
if ($tun.Count -eq 0) {
    throw 'No active TUN adapter found. Enable TUN Mode in v2rayN.'
}

$systemCurl = Join-Path $env:WINDIR 'System32\curl.exe'
if (-not (Test-Path -LiteralPath $systemCurl)) {
    throw "System curl.exe not found at $systemCurl."
}

$tempRoot = [IO.Path]::GetFullPath([IO.Path]::GetTempPath()).TrimEnd('\') + '\'
$testDir = Join-Path $tempRoot ('tarkov-route-test-' + [guid]::NewGuid().ToString('N'))
$resolvedTestDir = [IO.Path]::GetFullPath($testDir)
if (-not $resolvedTestDir.StartsWith($tempRoot, [StringComparison]::OrdinalIgnoreCase)) {
    throw 'Resolved test directory is outside the system temp directory.'
}

$bsgTest = Join-Path $resolvedTestDir 'BsgLauncher.exe'
$telegramTest = Join-Path $resolvedTestDir 'Telegram.exe'

New-Item -ItemType Directory -Path $resolvedTestDir | Out-Null
Copy-Item -LiteralPath $systemCurl -Destination $bsgTest
Copy-Item -LiteralPath $systemCurl -Destination $telegramTest

try {
    $directCountry = (& $bsgTest -sS --max-time 20 -A 'Tarkov split-routing verification' $CountryEndpoint).Trim().ToUpperInvariant()
    $proxyCountry = (& $telegramTest -sS --max-time 20 -A 'Tarkov split-routing verification' $CountryEndpoint).Trim().ToUpperInvariant()

    if ($directCountry -notmatch '^[A-Z]{2}$') {
        throw "Unexpected direct country response: '$directCountry'."
    }
    if ($proxyCountry -notmatch '^[A-Z]{2}$') {
        throw "Unexpected proxy country response: '$proxyCountry'."
    }
    if ($ExpectedDirectCountry -and $directCountry -ne $ExpectedDirectCountry.ToUpperInvariant()) {
        throw "Direct route country is $directCountry; expected $ExpectedDirectCountry."
    }
    if ($ExpectedProxyCountry -and $proxyCountry -ne $ExpectedProxyCountry.ToUpperInvariant()) {
        throw "Proxy route country is $proxyCountry; expected $ExpectedProxyCountry."
    }
    if ($directCountry -eq $proxyCountry) {
        throw "Both test processes exited through $directCountry. The split profile is not active or the VPN exits in the same country."
    }

    Write-Host "BsgLauncher route: $directCountry"
    Write-Host "Telegram route: $proxyCountry"
    Write-Host 'Split routing: PASS'
}
finally {
    if ([IO.Directory]::Exists($resolvedTestDir)) {
        Remove-Item -LiteralPath $resolvedTestDir -Recurse -Force
    }
}
