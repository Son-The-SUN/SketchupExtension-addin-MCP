param(
    [string]$Year,
    [switch]$Antigravity
)

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$project = Join-Path $root 'mcp-extension'
$pluginsRoot = Join-Path $env:APPDATA 'SketchUp'
$programRoot = Join-Path $env:ProgramFiles 'SketchUp'
$uv = (Get-Command uv.exe -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1).Source
if (-not $uv) {
    throw 'Install uv from https://docs.astral.sh/uv/getting-started/installation/ and reopen your terminal.'
}

if ($Year) {
    if ($Year -notmatch '^20[0-9]{2}$') { throw 'Supply a SketchUp year, for example install.bat 2026.' }
    $years = @($Year)
} else {
    $years = @(Get-ChildItem -LiteralPath $pluginsRoot, $programRoot -Directory -ErrorAction SilentlyContinue |
        Where-Object Name -Match '^SketchUp 20[0-9]{2}$' |
        ForEach-Object { $_.Name.Substring(9) } | Sort-Object -Unique)
}
if (-not $years) {
    throw 'No SketchUp versions found. Start SketchUp once or run install.bat with its year.'
}

& $uv sync --locked --project $project
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

$name = 'sketchup_extension_mcp'
$source = Join-Path $project $name
foreach ($version in $years) {
    $target = Join-Path $pluginsRoot "SketchUp $version\SketchUp\Plugins"
    New-Item -ItemType Directory -Force -Path $target | Out-Null
    $extension = Join-Path $target $name
    New-Item -ItemType Directory -Force -Path $extension | Out-Null
    Get-ChildItem -LiteralPath (Join-Path $source $name) |
        Copy-Item -Destination $extension -Recurse -Force
    Copy-Item -LiteralPath (Join-Path $project 'LICENSE'), (Join-Path $project 'NOTICE') -Destination $extension -Force
    Copy-Item -LiteralPath (Join-Path $source "$name.rb") -Destination $target -Force
    Write-Host "Installed bridge in $target"
}

$command = @('run', '--locked', '--project', $project, 'sketchup-mcp2')
$serverName = 'sketchup-extension'
$serverConfig = @{ command = $uv; args = $command }
if ($Antigravity) {
    $configDir = Join-Path $root '.agents'
    $configPath = Join-Path $configDir 'mcp_config.json'
    $config = [pscustomobject]@{ mcpServers = [pscustomobject]@{} }
    if (Test-Path -LiteralPath $configPath) {
        $config = Get-Content -LiteralPath $configPath -Raw -Encoding UTF8 | ConvertFrom-Json
        if ($config -isnot [pscustomobject]) { throw "Expected a JSON object in $configPath" }
        if ($null -eq $config.mcpServers) {
            $config | Add-Member -NotePropertyName mcpServers -NotePropertyValue ([pscustomobject]@{}) -Force
        }
        if ($config.mcpServers -isnot [pscustomobject]) {
            throw "Expected mcpServers to be a JSON object in $configPath"
        }
        # Keep settings for other servers and options such as this server's env.
        $existing = $config.mcpServers.PSObject.Properties[$serverName]
        if ($null -ne $existing) {
            if ($existing.Value -isnot [pscustomobject] -or
                $existing.Value.PSObject.Properties['serverUrl'] -or
                $existing.Value.PSObject.Properties['url']) {
                throw "A different server already uses the name '$serverName' in $configPath"
            }
            foreach ($key in $serverConfig.Keys) {
                $existing.Value | Add-Member -NotePropertyName $key -NotePropertyValue $serverConfig[$key] -Force
            }
        } else {
            $config.mcpServers | Add-Member -NotePropertyName $serverName -NotePropertyValue $serverConfig
        }
    } else {
        $config.mcpServers | Add-Member -NotePropertyName $serverName -NotePropertyValue $serverConfig
    }
    New-Item -ItemType Directory -Force -Path $configDir | Out-Null
    $json = $config | ConvertTo-Json -Depth 100
    [IO.File]::WriteAllText($configPath, $json + [Environment]::NewLine, [Text.UTF8Encoding]::new($false))
    Write-Host "Configured the Antigravity workspace in $configPath"
}

Write-Host 'Restart SketchUp and choose Extensions > SketchUp Extension MCP > Start Server.'
Write-Host 'Local MCP configuration for desktop apps:'
@{ mcpServers = @{ $serverName = $serverConfig } } |
    ConvertTo-Json -Depth 6
