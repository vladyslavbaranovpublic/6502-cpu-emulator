[CmdletBinding()]
param(
    [ValidateSet('Debug', 'Release')]
    [string] $Configuration = 'Debug',

    [ValidateSet('all', 'clean', 'rebuild', 'run')]
    [string] $Target = 'all'
)

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$make = (Get-Command mingw32-make.exe -ErrorAction SilentlyContinue).Source

if (-not $make) {
    throw 'mingw32-make.exe was not found on PATH. Install GNU Make or add C:\mingw64\bin to PATH.'
}

$makeArguments = @('-f', 'Makefile', $Target, "CONFIG=$Configuration", 'TOOLCHAIN=msvc')

Push-Location $root
try {
    if (Get-Command cl.exe -ErrorAction SilentlyContinue) {
        & $make @makeArguments
        exit $LASTEXITCODE
    }

    $vswhere = Join-Path ${env:ProgramFiles(x86)} 'Microsoft Visual Studio\Installer\vswhere.exe'
    if (-not (Test-Path $vswhere)) {
        throw 'Visual Studio Installer (vswhere.exe) was not found.'
    }

    $installationPath = & $vswhere -latest -products * -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -property installationPath
    if (-not $installationPath) {
        throw 'No Visual Studio installation with the Desktop development with C++ workload was found.'
    }

    $devCommand = Join-Path $installationPath 'Common7\Tools\VsDevCmd.bat'
    $quotedMakeArgs = ($makeArguments | ForEach-Object { '"' + ($_ -replace '"', '\"') + '"' }) -join ' '
    $command = '"{0}" -no_logo -arch=x64 && "{1}" {2}' -f $devCommand, $make, $quotedMakeArgs
    & cmd.exe /d /s /c $command
    exit $LASTEXITCODE
}
finally {
    Pop-Location
}

