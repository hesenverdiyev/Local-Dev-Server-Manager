# =====================================================================
# Local Dev Server Manager & Firewall Helper (Auto-Network Fix)
# =====================================================================

# 1. Self-Elevate
$currentUser = [Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()
$isAdmin = $currentUser.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)

if (-not $isAdmin) {
    Write-Host "Requesting Administrator privileges..." -ForegroundColor Yellow
    Start-Process powershell.exe -Verb RunAs -ArgumentList "-NoProfile -ExecutionPolicy Bypass -File `"$PSCommandPath`""
    Exit
}

$global:openPorts = @()
$global:changedProfiles = @()

# 2. Network Fix (STORE OLD STATE)
function Fix-NetworkProfile {
    $publicProfiles = Get-NetConnectionProfile | Where-Object { $_.NetworkCategory -eq 'Public' }

    foreach ($profile in $publicProfiles) {
        Write-Host "`n[!] '$($profile.Name)' is Public -> switching to Private" -ForegroundColor Yellow
        
        try {
            # Store original state
            $global:changedProfiles += $profile.Name

            Set-NetConnectionProfile -Name $profile.Name -NetworkCategory Private
            Write-Host "[+] Changed to Private" -ForegroundColor Green
        } catch {
            Write-Host "[-] Failed to change network profile" -ForegroundColor Red
        }
    }
}

# RESTORE OLD STATE
function Restore-NetworkProfile {
    foreach ($name in $global:changedProfiles) {
        Write-Host "`nRestoring '$name' back to Public..." -ForegroundColor Yellow
        try {
            Set-NetConnectionProfile -Name $name -NetworkCategory Public
            Write-Host "[+] Restored to Public" -ForegroundColor Green
        } catch {
            Write-Host "[-] Failed to restore profile" -ForegroundColor Red
        }
    }
}

function Get-ActiveLocalIPs {
    $adapters = Get-NetAdapter | Where-Object { 
        $_.Status -eq 'Up' -and 
        $_.Virtual -eq $false -and 
        $_.InterfaceAlias -notmatch "vEthernet|WSL|Tailscale|ZeroTier|Loopback"
    }

    $ipList = @()
    foreach ($adapter in $adapters) {
        $ips = Get-NetIPAddress -InterfaceIndex $adapter.ifIndex -AddressFamily IPv4 -ErrorAction SilentlyContinue
        foreach ($ip in $ips) {
            if ($ip.IPAddress -ne "127.0.0.1") {
                $ipList += [PSCustomObject]@{
                    Interface = $adapter.InterfaceAlias
                    IPAddress = $ip.IPAddress
                }
            }
        }
    }
    return $ipList
}

function Show-QRCode {
    param([string]$Url)
    Write-Host "`nQR for: $Url" -ForegroundColor Cyan
    curl.exe -s "https://qrenco.de/$Url"
}

function Cleanup-Firewall {
    if ($global:openPorts.Count -gt 0) {
        Write-Host "`nCleaning firewall..." -ForegroundColor Yellow
        foreach ($port in $global:openPorts) {
            $ruleName = "TempDevServer_Port_$port"
            Remove-NetFirewallRule -DisplayName $ruleName -ErrorAction SilentlyContinue | Out-Null
            Write-Host "[-] Removed port $port" -ForegroundColor Green
        }
    }
}

# === START: AUTO FIX NETWORK ===
Fix-NetworkProfile

# 3. Loop
Write-Host "=========================================" -ForegroundColor Cyan
Write-Host " Local Dev Server Manager" -ForegroundColor Cyan
Write-Host "=========================================" -ForegroundColor Cyan
Write-Host "Commands:"
Write-Host "  open <port>"
Write-Host "  exit`n"

try {
    while ($true) {
        $inputStr = Read-Host "DevTool>"
        if ([string]::IsNullOrWhiteSpace($inputStr)) { continue }

        $parts = $inputStr -split ' ', 2
        $cmd = $parts[0].ToLower()
        $arg = if ($parts.Count -gt 1) { $parts[1] } else { "" }

        switch ($cmd) {
            "open" {
                if (-not [int]::TryParse($arg, [ref]$null)) {
                    Write-Host "Usage: open 3000" -ForegroundColor Red
                    continue
                }

                $port = [int]$arg
                $ruleName = "TempDevServer_Port_$port"

                if (-not (Get-NetFirewallRule -DisplayName $ruleName -ErrorAction SilentlyContinue)) {
                    New-NetFirewallRule -DisplayName $ruleName -Direction Inbound -LocalPort $port -Protocol TCP -Action Allow | Out-Null
                    $global:openPorts += $port
                    Write-Host "[+] Opened port $port" -ForegroundColor Green
                }

                $localIps = Get-ActiveLocalIPs
                foreach ($net in $localIps) {
                    $url = "http://$($net.IPAddress):$port"
                    Write-Host "`n$($net.Interface): $url"
                    Show-QRCode -Url $url
                }
            }

            "exit" {
                break
            }

            default {
                Write-Host "Unknown command" -ForegroundColor Red
            }
        }
    }
}
finally {
    Cleanup-Firewall
    Restore-NetworkProfile
    Write-Host "Exited cleanly." -ForegroundColor Cyan
    Start-Sleep -Seconds 2
}