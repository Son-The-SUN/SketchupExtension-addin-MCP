param(
    [string]$Year,
    [switch]$Antigravity
)

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$project = Join-Path $root 'mcp-extension'
$pluginsRoot = Join-Path $env:APPDATA 'SketchUp'
$programRoot = Join-Path $env:ProgramFiles 'SketchUp'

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

$uv = (Get-Command uv.exe -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1).Source
if (-not $uv) {
    $winget = (Get-Command winget.exe -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1).Source
    if (-not $winget) {
        throw 'WinGet is unavailable. Install uv from https://docs.astral.sh/uv/getting-started/installation/ and rerun install.bat.'
    }
    Write-Host 'Installing uv for the current Windows user...'
    & $winget install --id astral-sh.uv --exact --source winget --scope user --accept-package-agreements --accept-source-agreements --disable-interactivity
    $wingetExit = $LASTEXITCODE

    # The running PowerShell process does not inherit WinGet's changes to PATH.
    $env:Path = $env:Path + ';' + [Environment]::GetEnvironmentVariable('Path', 'User')
    $uv = (Get-Command uv.exe -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1).Source
    if (-not $uv) {
        throw "uv is unavailable after WinGet (exit code $wingetExit). See https://docs.astral.sh/uv/getting-started/installation/ and rerun install.bat."
    }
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
    New-Item -ItemType File -Path (Join-Path $extension 'start-on-launch') -Force | Out-Null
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
} else {
    $configDir = Join-Path $root '.codex'
    $configPath = Join-Path $configDir 'config.toml'
    # JSON basic strings and string arrays can also be read as TOML.
    $commandToml = ConvertTo-Json -InputObject $uv -Compress
    $argsToml = ConvertTo-Json -InputObject $command -Compress
    $config = "[mcp_servers.sketchup-extension]`r`ncommand = $commandToml`r`nargs = $argsToml`r`n"
    New-Item -ItemType Directory -Force -Path $configDir | Out-Null
    if (-not (Test-Path -LiteralPath $configPath -PathType Leaf)) {
        $stream = [IO.File]::Open($configPath, [IO.FileMode]::CreateNew)
        try {
            $bytes = [Text.Encoding]::UTF8.GetBytes($config)
            $stream.Write($bytes, 0, $bytes.Length)
        } finally {
            $stream.Dispose()
        }
        Write-Host "Configured the Codex project in $configPath"
    } elseif ([IO.File]::ReadAllText($configPath) -ne $config) {
        Write-Warning 'The Codex project already has a config.toml. Review its MCP settings using the configuration below.'
    }
}

Write-Host 'Open or restart SketchUp so the bridge can load. Then open this folder in a local AI session.'
Write-Host 'Local MCP configuration for desktop apps:'
@{ mcpServers = @{ $serverName = $serverConfig } } |
    ConvertTo-Json -Depth 6
