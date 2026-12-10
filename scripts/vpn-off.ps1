# WireSlammer VPN Mode Disable Script
# Run this AFTER disconnecting wireslammer and WireGuard
# Requires: Administrator privileges

# Remove registry fix for DNS
Remove-ItemProperty -Path "HKLM:\Software\Policies\Microsoft\Windows NT\DNSClient" -Name "DisableSmartNameResolution" -ErrorAction SilentlyContinue

# Disable DNS blocking firewall rules
Disable-NetFirewallRule -DisplayName "Block DNS Leak - WiFi" -ErrorAction SilentlyContinue
Disable-NetFirewallRule -DisplayName "Block DNS Leak - Ethernet" -ErrorAction SilentlyContinue

# Disable ICMP firewall rules
Disable-NetFirewallRule -DisplayName "Wireslammer ICMP Outbound" -ErrorAction SilentlyContinue
Disable-NetFirewallRule -DisplayName "Wireslammer ICMP Inbound" -ErrorAction SilentlyContinue

# Restore automatic DNS on physical adapters
Get-NetAdapter | Where-Object {$_.Status -eq "Up" -and $_.InterfaceDescription -notmatch "WireGuard"} | Set-DnsClientServerAddress -ResetServerAddresses

# Flush DNS cache
ipconfig /flushdns | Out-Null

Write-Host "Registry fix removed" -ForegroundColor Green
Write-Host "DNS restored to automatic" -ForegroundColor Green
Write-Host "Firewall rules disabled" -ForegroundColor Green
Write-Host ""
Write-Host "NORMAL MODE ENABLED" -ForegroundColor Cyan
Write-Host "Internet should work normally without VPN." -ForegroundColor Cyan
