# WireSlammer VPN Mode Enable Script
# Run this BEFORE starting wireslammer and WireGuard
# Requires: Administrator privileges

# Apply registry fix for DNS
If (-not (Test-Path "HKLM:\Software\Policies\Microsoft\Windows NT\DNSClient")) {
    New-Item -Path "HKLM:\Software\Policies\Microsoft\Windows NT\DNSClient" -Force | Out-Null
}
Set-ItemProperty -Path "HKLM:\Software\Policies\Microsoft\Windows NT\DNSClient" -Name "DisableSmartNameResolution" -Value 1 -Type DWord

# Remove DNS from physical adapters
Get-NetAdapter | Where-Object {$_.Status -eq "Up" -and $_.InterfaceDescription -notmatch "WireGuard"} | Set-DnsClientServerAddress -ResetServerAddresses

# Enable DNS blocking firewall rules
if (-not (Get-NetFirewallRule -DisplayName "Block DNS Leak - WiFi" -ErrorAction SilentlyContinue)) {
    New-NetFirewallRule -DisplayName "Block DNS Leak - WiFi" -Direction Outbound -Protocol UDP -RemotePort 53 -InterfaceType Wireless -Action Block -Enabled True | Out-Null
} else {
    Enable-NetFirewallRule -DisplayName "Block DNS Leak - WiFi"
}

if (-not (Get-NetFirewallRule -DisplayName "Block DNS Leak - Ethernet" -ErrorAction SilentlyContinue)) {
    New-NetFirewallRule -DisplayName "Block DNS Leak - Ethernet" -Direction Outbound -Protocol UDP -RemotePort 53 -InterfaceType Wired -Action Block -Enabled True | Out-Null
} else {
    Enable-NetFirewallRule -DisplayName "Block DNS Leak - Ethernet"
}

# Enable ICMP firewall rules for ICMP mode
if (-not (Get-NetFirewallRule -DisplayName "Wireslammer ICMP Outbound" -ErrorAction SilentlyContinue)) {
    New-NetFirewallRule -DisplayName "Wireslammer ICMP Outbound" -Protocol ICMPv4 -Direction Outbound -Action Allow -Enabled True | Out-Null
} else {
    Enable-NetFirewallRule -DisplayName "Wireslammer ICMP Outbound"
}

if (-not (Get-NetFirewallRule -DisplayName "Wireslammer ICMP Inbound" -ErrorAction SilentlyContinue)) {
    New-NetFirewallRule -DisplayName "Wireslammer ICMP Inbound" -Protocol ICMPv4 -Direction Inbound -Action Allow -Enabled True | Out-Null
} else {
    Enable-NetFirewallRule -DisplayName "Wireslammer ICMP Inbound"
}

Write-Host "Registry fix applied" -ForegroundColor Green
Write-Host "DNS removed from physical adapters" -ForegroundColor Green
Write-Host "DNS leak protection enabled" -ForegroundColor Green
Write-Host "ICMP mode enabled" -ForegroundColor Green
Write-Host ""
Write-Host "VPN MODE ENABLED" -ForegroundColor Cyan
Write-Host "You can now start wireslammer and WireGuard." -ForegroundColor Cyan
Write-Host ""
Write-Host "WARNING: Internet will NOT work until WireGuard is connected!" -ForegroundColor Yellow
