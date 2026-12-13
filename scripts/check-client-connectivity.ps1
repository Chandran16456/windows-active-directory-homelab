<#
.SYNOPSIS
  Read-only CLIENT01 network and Active Directory discovery checks.
.DESCRIPTION
  Does not alter network configuration. Run on the Windows 11 client VM.
#>
[CmdletBinding()]
param(
    [string]$DomainControllerIP = '192.168.56.10',
    [string]$DomainName = 'corp.example.test'
)

Write-Host '=== Client hostname and adapters ===' -ForegroundColor Cyan
hostname
Get-NetAdapter | Format-Table Name,Status,InterfaceDescription -AutoSize
Get-NetIPAddress -AddressFamily IPv4 |
    Format-Table InterfaceAlias,IPAddress,PrefixLength -AutoSize

Write-Host '=== IPv4 routes ===' -ForegroundColor Cyan
Get-NetRoute -AddressFamily IPv4 |
    Format-Table DestinationPrefix,NextHop,InterfaceAlias -AutoSize

Write-Host '=== DNS servers ===' -ForegroundColor Cyan
Get-DnsClientServerAddress -AddressFamily IPv4 |
    Format-Table InterfaceAlias,ServerAddresses -AutoSize

Write-Host '=== DC01 LDAP TCP/389 ===' -ForegroundColor Cyan
Test-NetConnection -ComputerName $DomainControllerIP -Port 389 -WarningAction SilentlyContinue |
    Select-Object ComputerName,RemoteAddress,SourceAddress,PingSucceeded,TcpTestSucceeded |
    Format-List

Write-Host '=== IPv4 neighbor cache ===' -ForegroundColor Cyan
Get-NetNeighbor -AddressFamily IPv4 -ErrorAction SilentlyContinue |
    Format-Table InterfaceAlias,IPAddress,LinkLayerAddress,State -AutoSize

Write-Host '=== Domain discovery SRV lookup ===' -ForegroundColor Cyan
try {
    Resolve-DnsName -Name "_ldap._tcp.dc._msdcs.$DomainName" -Type SRV -Server $DomainControllerIP -ErrorAction Stop |
        Select-Object NameTarget,Port,Priority |
        Format-Table -AutoSize
} catch {
    Write-Warning "DNS discovery failed: $($_.Exception.Message)"
}
