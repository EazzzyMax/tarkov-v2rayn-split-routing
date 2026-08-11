[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
$repoRoot = Split-Path -Parent $PSScriptRoot
$routesDir = Join-Path $repoRoot 'routes'

function Assert-Route {
    param(
        [bool]$Condition,
        [string]$Message
    )

    if (-not $Condition) {
        throw $Message
    }
}

$routeFiles = @(Get-ChildItem -LiteralPath $routesDir -Filter 'tarkov-split-*.json' -File | Sort-Object Name)
Assert-Route ($routeFiles.Count -eq 2) "Expected exactly two route files, found $($routeFiles.Count)."

foreach ($file in $routeFiles) {
    $raw = Get-Content -LiteralPath $file.FullName -Raw -Encoding UTF8
    $parsedRules = $raw | ConvertFrom-Json
    $rules = @($parsedRules)

    Assert-Route ($rules.Count -ge 8) "$($file.Name): too few rules."
    Assert-Route ($raw -notmatch '(?i)vless://|vmess://|trojan://|ss://|privateKey|publicKey|serverName|subscription|5\.254\.') "$($file.Name): possible VPN secret or endpoint found."
    Assert-Route ($raw -notmatch '(?i)\"outbounds\"|\"streamSettings\"|\"servers\"|\"uuid\"|\"password\"') "$($file.Name): route file contains forbidden connection fields."

    foreach ($rule in $rules) {
        Assert-Route (@('direct', 'proxy', 'block') -contains $rule.outboundTag) "$($file.Name): invalid outboundTag '$($rule.outboundTag)'."
        Assert-Route ($rule.enabled -eq $true) "$($file.Name): every published rule must be enabled."
    }

    $tarkovDirect = @($rules | Where-Object {
        $_.outboundTag -eq 'direct' -and @($_.process) -contains 'BsgLauncher.exe' -and @($_.process) -contains 'EscapeFromTarkov.exe'
    })
    Assert-Route ($tarkovDirect.Count -eq 1) "$($file.Name): missing unique Tarkov process-direct rule."

    $appsProxy = @($rules | Where-Object {
        $_.outboundTag -eq 'proxy' -and @($_.process) -contains 'Telegram.exe' -and @($_.process) -contains 'Discord.exe' -and @($_.process) -contains 'ChatGPT.exe'
    })
    Assert-Route ($appsProxy.Count -eq 1) "$($file.Name): missing unique app process-proxy rule."

    $directIndex = [array]::IndexOf($rules, $tarkovDirect[0])
    $proxyIndex = [array]::IndexOf($rules, $appsProxy[0])
    Assert-Route ($directIndex -ge 0 -and $directIndex -lt $proxyIndex) "$($file.Name): Tarkov direct rule must precede app proxy rule."

    $unsafeUdpRules = @($rules | Where-Object {
        $_.outboundTag -eq 'proxy' -and
        $_.network -match 'udp' -and
        -not $_.process -and
        $_.port -match '50000-65535'
    })
    Assert-Route ($unsafeUdpRules.Count -eq 0) "$($file.Name): unsafe unscoped Discord high-UDP rule found."

    $last = $rules[-1]
    Assert-Route ($last.outboundTag -eq 'direct' -and $last.port -eq '0-65535') "$($file.Name): final user rule must be direct 0-65535."

    $containsRuBlocked = $raw -match 'ru-blocked'
    if ($file.Name -match 'standard') {
        Assert-Route (-not $containsRuBlocked) "$($file.Name): Standard must not depend on ru-blocked assets."
    }
    if ($file.Name -match 'runetfreedom') {
        Assert-Route $containsRuBlocked "$($file.Name): RunetFreedom variant must include ru-blocked assets."
    }

    Write-Host "PASS $($file.Name): $($rules.Count) rules"
}

$templatePath = Join-Path $routesDir 'template.json'
$templateRaw = Get-Content -LiteralPath $templatePath -Raw -Encoding UTF8
$template = $templateRaw | ConvertFrom-Json
Assert-Route ($template.version -eq 'TTS1') 'template.json: unexpected version.'
Assert-Route (@($template.routingItems).Count -eq 2) 'template.json: expected two routing items.'

foreach ($item in @($template.routingItems)) {
    Assert-Route ($item.domainStrategy -eq 'IPOnDemand') "template.json: $($item.remarks) must use IPOnDemand."
    Assert-Route ($item.url -match '^https://raw\.githubusercontent\.com/EazzzyMax/tarkov-v2rayn-split-routing/main/routes/tarkov-split-') "template.json: invalid raw URL for $($item.remarks)."
}

Write-Host 'PASS template.json'
Write-Host 'All route validations passed.'
