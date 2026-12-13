# Token Quest: Codex Edition — one-line installer for WINDOWS 10/11.
# Paste this in PowerShell:
#
#   powershell -ExecutionPolicy Bypass -c "irm https://raw.githubusercontent.com/iamnippon/tokenquest-codex-redteam/master/setup.ps1 | iex"
#
# The Codex Edition runs inside WSL/Ubuntu and is an ADD-ON to Token Quest, so install
# Token Quest for Windows FIRST (it sets up WSL, Ubuntu and background services):
#   powershell -ExecutionPolicy Bypass -c "irm https://raw.githubusercontent.com/iamnippon/tokenquest/main/setup.ps1 | iex"
#
# This script then:
#   1. Runs the Codex Edition installer inside Ubuntu (asks for your SEPARATE free keys; Enter skips any).
#   2. Adds  codex-free  and  tokenquest-codex  as Windows commands (any CMD/PowerShell folder).
#   3. Puts a "Token Quest Codex Edition" shortcut on your Desktop and Start menu.
# Run the same line again to update. To remove the Windows commands/shortcuts, set TQC_REMOVE=1 first.

function Install-CodexEdition {
    $ErrorActionPreference = 'Continue'
    $AppDir  = Join-Path $env:LOCALAPPDATA 'TokenQuestCodex'
    $BinDir  = Join-Path $AppDir 'bin'
    $env:WSL_UTF8 = '1'
    $Test    = $env:TQC_TEST -eq '1'   # CI: skip WSL/Ubuntu + in-Ubuntu install, test only the Windows parts
    $Desktop  = [Environment]::GetFolderPath('Desktop')
    $Programs = [Environment]::GetFolderPath('Programs')
    $Links    = @((Join-Path $Desktop 'Token Quest Codex Edition.lnk'), (Join-Path $Programs 'Token Quest Codex Edition.lnk'))

    function Say($t)  { Write-Host ''; Write-Host "==> $t" -ForegroundColor Green }
    function Warn($t) { Write-Host "!! $t" -ForegroundColor Yellow }
    function Ok($t)   { Write-Host "OK $t" -ForegroundColor Cyan }

    if ($env:TQC_REMOVE -eq '1') {
        foreach ($l in $Links) { Remove-Item -LiteralPath $l -ErrorAction SilentlyContinue }
        Remove-Item -LiteralPath $AppDir -Recurse -Force -ErrorAction SilentlyContinue
        $p = [Environment]::GetEnvironmentVariable('Path', 'User')
        if ($p) { [Environment]::SetEnvironmentVariable('Path', (($p -split ';') | Where-Object { $_ -and $_ -ne $BinDir }) -join ';', 'User') }
        Ok 'Removed the Windows commands and shortcuts. Ubuntu is unchanged.'
        Write-Host 'To remove it inside Ubuntu too:  ~/tokenquest-codex/uninstall.sh'
        return
    }

    $Distro = if ($env:TQC_DISTRO) { $env:TQC_DISTRO } else { 'Ubuntu' }
    if (-not $Test) {
        # ---- need WSL + Ubuntu (set up by Token Quest for Windows) ----
        if (-not (Get-Command wsl.exe -ErrorAction SilentlyContinue)) {
            Warn 'WSL is not available. Install Token Quest for Windows first (it sets up WSL + Ubuntu):'
            Write-Host '  powershell -ExecutionPolicy Bypass -c "irm https://raw.githubusercontent.com/iamnippon/tokenquest/main/setup.ps1 | iex"'
            return
        }
        $found = & wsl.exe -l -q 2>$null | ForEach-Object { ($_ -replace "`0", '').Trim() } | Where-Object { $_ -like 'Ubuntu*' } | Select-Object -First 1
        if ($found) { $Distro = $found }
        $who = (& wsl.exe -d $Distro -e whoami 2>$null | Select-Object -First 1)
        if (-not $who -or $who.Trim() -eq 'root') {
            Warn "Ubuntu has no normal user yet. Install Token Quest for Windows first (link above), then run this again."
            return
        }
        Ok "Using Ubuntu distro: $Distro (user $($who.Trim()))"

        # ---- run the Codex Edition installer inside Ubuntu ----
        Say 'Installing the Codex Edition inside Ubuntu'
        Write-Host 'It checks for the Token Quest base, then asks for your SEPARATE free keys (Enter skips any).'
        & wsl.exe -d $Distro --cd '~' -e /bin/bash -lc 'curl -fsSL https://raw.githubusercontent.com/iamnippon/tokenquest-codex-redteam/master/setup.sh | bash'
        if ($LASTEXITCODE -ne 0) { Warn 'The installer inside Ubuntu stopped early. Run the same line again to continue.' }
    }

    # ---- Windows commands (CMD and PowerShell) ----
    Say 'Adding commands to Windows (codex-free, tokenquest-codex)'
    New-Item -ItemType Directory -Force -Path $BinDir | Out-Null
    $shim = @'
@echo off
setlocal
set "D=%CD%"
if "%D:~-1%"=="\" set "D=%D%."
wsl.exe -d {DISTRO} --cd "%D%" -e /bin/bash -ic "{CMD} \"$@\"" {CMD} %*
'@
    foreach ($c in 'codex-free','codex-free-keys','codex-free-status') {
        $text = $shim.Replace('{DISTRO}', $Distro).Replace('{CMD}', $c) -replace "`r?`n", "`r`n"
        [IO.File]::WriteAllText((Join-Path $BinDir "$c.cmd"), $text, [Text.Encoding]::ASCII)
    }
    $launch = "@echo off`r`nstart `"`" wsl.exe -d $Distro --cd ~ -e /bin/bash -lc `"exec ~/.local/bin/tokenquest-codex`"`r`n"
    [IO.File]::WriteAllText((Join-Path $BinDir 'tokenquest-codex.cmd'), $launch, [Text.Encoding]::ASCII)

    $userPath = [Environment]::GetEnvironmentVariable('Path', 'User')
    if (-not (($userPath -split ';') -contains $BinDir)) {
        $new = if ($userPath) { "$userPath;$BinDir" } else { $BinDir }
        [Environment]::SetEnvironmentVariable('Path', $new, 'User')
        Ok 'Added the commands to your PATH (open a NEW terminal to use them).'
    }

    # ---- Desktop + Start-menu shortcut ----
    $sh = New-Object -ComObject WScript.Shell
    foreach ($l in $Links) {
        $sc = $sh.CreateShortcut($l)
        $sc.TargetPath = (Join-Path $BinDir 'tokenquest-codex.cmd')
        $sc.Description = 'Token Quest: Codex Edition — free AI pentest agent'
        $sc.Save()
    }
    Ok 'Shortcut added to Desktop and Start menu.'
    Say 'Done. Open "Token Quest Codex Edition", or run  codex-free  in a project folder.'
}
Install-CodexEdition
