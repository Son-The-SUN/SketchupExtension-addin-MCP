param(
    [string]$Year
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
Write-Host 'Restart SketchUp and choose Extensions > SketchUp Extension MCP > Start Server.'
Write-Host 'Local MCP configuration for Claude Desktop or Antigravity (merge into your existing mcpServers):'
@{ mcpServers = @{ 'sketchup-extension' = @{ command = $uv; args = $command } } } |
    ConvertTo-Json -Depth 6
