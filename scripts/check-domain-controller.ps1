<#
.SYNOPSIS
  Read-only Domain Controller health checks.
.DESCRIPTION
  For the isolated Windows Server 2025 home lab. Does not modify configuration.
#>
[CmdletBinding()]
param(
    [string]$ExpectedDomain = 'corp.example.test',
    [string]$ExpectedIP = '192.168.56.10'
)

Write-Host '=== Server identity and network ===' -ForegroundColor Cyan
hostname
Get-NetAdapter | Format-Table Name,Status,InterfaceDescription -AutoSize
Get-NetIPAddress -AddressFamily IPv4 |
    Format-Table InterfaceAlias,IPAddress,PrefixLength -AutoSize

Write-Host '=== Directory and DNS services ===' -ForegroundColor Cyan
Get-Service NTDS,DNS -ErrorAction Continue |
    Format-Table Name,Status,DisplayName -AutoSize

Write-Host '=== Domain ===' -ForegroundColor Cyan
try {
    Import-Module ActiveDirectory -ErrorAction Stop
    Get-ADDomain -ErrorAction Stop |
        Select-Object DNSRoot,NetBIOSName,DomainMode |
        Format-List
} catch {
    Write-Warning "Domain query failed: $($_.Exception.Message)"
}

Write-Host '=== LDAP listener ===' -ForegroundColor Cyan
Get-NetTCPConnection -LocalPort 389 -State Listen -ErrorAction SilentlyContinue |
    Format-Table LocalAddress,LocalPort,State -AutoSize

Write-Host '=== LDAP connection to host-only IP ===' -ForegroundColor Cyan
Test-NetConnection -ComputerName $ExpectedIP -Port 389 -WarningAction SilentlyContinue |
    Select-Object ComputerName,RemotePort,TcpTestSucceeded |
    Format-List

Write-Host '=== AD DNS discovery ===' -ForegroundColor Cyan
try {
    Resolve-DnsName -Name "_ldap._tcp.dc._msdcs.$ExpectedDomain" -Type SRV -Server $ExpectedIP -ErrorAction Stop |
        Select-Object NameTarget,Port,Priority,Weight |
        Format-Table -AutoSize
} catch {
    Write-Warning "DNS discovery failed: $($_.Exception.Message)"
}
