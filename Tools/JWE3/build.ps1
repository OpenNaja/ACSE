<#
.SYNOPSIS
    Builds ACSE (and the ACSETest smoke-test mod) for Jurassic World Evolution 3.

.DESCRIPTION
    Packs Source\ACSE and Examples\JWE3\ACSETest into Init.ovl / Main.ovl
    using cobra-tools (https://github.com/OpenNaja/cobra-tools) in
    "Jurassic World Evolution 3" mode, writing to
    Release\Jurassic World Evolution 3\<Mod>. Each OVL is extracted again
    afterwards and its Lua files compared byte for byte with the sources.

.PARAMETER CobraTools
    Folder of a cobra-tools checkout. cobra-tools needs Python 3.11; the
    script uses <CobraTools>\venv\Scripts\python.exe when it exists.

.PARAMETER Install
    Also copy the built mods into this ovldata folder, for example
    "C:\Program Files (x86)\Steam\steamapps\common\Jurassic World Evolution 3\Win64\ovldata".

.PARAMETER SkipTest
    Do not build the ACSETest mod.

.EXAMPLE
    .\Tools\JWE3\build.ps1 -CobraTools C:\JWE3-Modding\cobra-tools
#>
param(
    [Parameter(Mandatory = $true)][string]$CobraTools,
    [string]$Install,
    [switch]$SkipTest
)

$ErrorActionPreference = 'Stop'
$Game = 'Jurassic World Evolution 3'
$Repo = (Resolve-Path (Join-Path $PSScriptRoot '..\..')).Path
$Stage = Join-Path $env:TEMP 'acse-jwe3-build'
$ReleaseRoot = Join-Path $Repo "Release\$Game"

$Python = Join-Path $CobraTools 'venv\Scripts\python.exe'
if (-not (Test-Path $Python)) { $Python = 'python' }
$OvlTool = Join-Path $CobraTools 'ovl_tool_cmd.py'
if (-not (Test-Path $OvlTool)) { throw "ovl_tool_cmd.py not found in $CobraTools" }

function Invoke-OvlTool([string[]]$ToolArgs) {
    & $Python $OvlTool @ToolArgs 2>&1 | ForEach-Object { "$_" } | Where-Object { $_ -match 'ERROR|Traceback' } | ForEach-Object { Write-Warning $_ }
    if ($LASTEXITCODE -ne 0) { throw "ovl_tool_cmd.py failed: $($ToolArgs -join ' ')" }
}

# Builds one mod. $Parts maps an OVL name (Init/Main) to its source folder.
function Build-Mod([string]$Name, [hashtable]$Parts, [string]$Manifest, [string]$VersionText) {
    $Out = Join-Path $ReleaseRoot $Name
    New-Item -ItemType Directory -Force $Out | Out-Null
    foreach ($Part in $Parts.Keys) {
        $Src = $Parts[$Part]
        $Dir = Join-Path $Stage "$Name\$Part"
        Remove-Item $Dir -Recurse -Force -ErrorAction SilentlyContinue
        New-Item -ItemType Directory -Force $Dir | Out-Null
        # The game looks modules up in lower case; ovls.include is a build list, not content.
        Get-ChildItem $Src -File | Where-Object Name -ne 'ovls.include' | ForEach-Object {
            Copy-Item $_.FullName (Join-Path $Dir $_.Name.ToLower())
        }
        $Ovl = Join-Path $Out "$Part.ovl"
        Write-Host "Packing $Name\$Part.ovl"
        Invoke-OvlTool @('new', '-g', $Game, '-i', $Dir, '-o', $Ovl, '-f')

        # Verify: extract again and compare every Lua file with its source.
        $Check = Join-Path $Stage "$Name\verify-$Part"
        Remove-Item $Check -Recurse -Force -ErrorAction SilentlyContinue
        Invoke-OvlTool @('extract', '-g', $Game, '-o', $Check, $Ovl)
        foreach ($Lua in Get-ChildItem $Dir -Filter *.lua -File) {
            $Got = Join-Path $Check $Lua.Name
            if (-not (Test-Path $Got) -or (Get-FileHash $Got).Hash -ne (Get-FileHash $Lua.FullName).Hash) {
                throw "Verification failed for $Name\$Part.ovl: $($Lua.Name)"
            }
        }
    }
    Copy-Item $Manifest (Join-Path $Out 'Manifest.xml') -Force
    Set-Content (Join-Path $Out 'Version.txt') $VersionText -Encoding utf8
    Write-Host "Built $Out" -ForegroundColor Green
    return $Out
}

$Version = ([regex]::Match((Get-Content (Join-Path $Repo 'Source\ACSE\Init\acse.default.lua') -Raw), 'versionNumber\s*=\s*([0-9.]+)')).Groups[1].Value
$Built = @()

$Built += Build-Mod 'ACSE' @{
    Init = Join-Path $Repo 'Source\ACSE\Init'
    Main = Join-Path $Repo 'Source\ACSE\Main'
} (Join-Path $Repo 'Source\ACSE\Manifest.xml') "ACSE $Version for $Game (experimental)"

if (-not $SkipTest) {
    $TestSrc = Join-Path $Repo 'Examples\JWE3\ACSETest'
    $Built += Build-Mod 'ACSETest' @{
        Init = Join-Path $TestSrc 'Init'
        Main = Join-Path $TestSrc 'Main'
    } (Join-Path $TestSrc 'Manifest.xml') "ACSETest smoke-test mod for ACSE $Version on $Game"
}

if ($Install) {
    if (-not (Test-Path (Join-Path $Install 'GameMain'))) { throw "$Install does not look like a JWE3 ovldata folder (no GameMain)" }
    foreach ($Mod in $Built) {
        $Dest = Join-Path $Install (Split-Path $Mod -Leaf)
        New-Item -ItemType Directory -Force $Dest | Out-Null
        Copy-Item (Join-Path $Mod '*') $Dest -Force
        Write-Host "Installed $Dest" -ForegroundColor Green
    }
}
