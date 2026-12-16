# BTL Remote Administration Console

A WPF remote support tool written in PowerShell, in the style of DameWare (`remoteAdminBTL.ps1`).

![BTL Remote Administration Console](docs/screenshot.png)

## Features
- Sign in with a `-sa` admin account (credentials are entered at runtime, never stored in the script)
- RDP and session shadowing
- PowerShell Remoting, WMI system info, services and registry tools
- Shortcuts to the standard MMC remote tools

## Requirements
- Windows PowerShell 5.1+
- RSAT tools
- WinRM enabled on the target machines

## Usage
```powershell
powershell -ExecutionPolicy Bypass -File .\remoteAdminBTL.ps1
```
