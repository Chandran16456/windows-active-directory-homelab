# Deployment Runbook

This runbook describes the configuration used for the lab. Check [PROGRESS.md](../PROGRESS.md) for verified results.

## 1. Virtual machines

- **DC01**: Windows Server 2025 Desktop Experience, VirtualBox, 4 GB RAM and 2 vCPU suggested.
- **CLIENT01**: Windows 11 Pro, VirtualBox, about 4 GB RAM and 2 vCPU suggested.
- Both connect to the same named **VirtualBox Host-only Ethernet Adapter**. VirtualBox configuration alone does not assign IPs inside Windows.
- Prefer VM snapshots **before** disruptive changes, never publish snapshots or virtual disks.

## 2. IP configuration

On DC01, identify adapter aliases and addresses:

```powershell
hostname
Get-NetAdapter
Get-NetIPAddress -AddressFamily IPv4 | Format-Table InterfaceAlias,IPAddress,PrefixLength
```

The verified host-only address is `192.168.56.10/24`. If configuring it from scratch, choose the actual host-only adapter alias and confirm the IP is unused:

```powershell
New-NetIPAddress -InterfaceAlias 'Ethernet 2' -IPAddress 192.168.56.10 -PrefixLength 24
Set-DnsClientServerAddress -InterfaceAlias 'Ethernet 2' -ServerAddresses 192.168.56.10
```

Run only if the address isn't already assigned. Do **not** add a gateway to the isolated host-only NIC.

On CLIENT01, after identifying its actual adapter and confirming no conflicting address:

```powershell
New-NetIPAddress -InterfaceAlias 'Ethernet' -IPAddress 192.168.56.20 -PrefixLength 24
Set-DnsClientServerAddress -InterfaceAlias 'Ethernet' -ServerAddresses 192.168.56.10
Get-NetIPConfiguration
```

## 3. Windows Server domain deployment

The walkthrough installed the AD DS role via Server Manager → Manage → Add Roles and Features, then promoted DC01 via **Add a new forest**, using the isolated training domain `corp.example.test`, NetBIOS `CORP`, and DNS on DC01. The successful `Get-ADDomain` output confirms promotion.

Verification commands:

```powershell
Get-ADDomain
Get-ADDomainController -Filter *
Get-Service NTDS,DNS
Get-NetTCPConnection -LocalPort 389 -State Listen
```

## 4. Client connectivity and domain join — not yet verified

First run from CLIENT01:

```powershell
Test-NetConnection 192.168.56.10 -Port 389
Resolve-DnsName -Name '_ldap._tcp.dc._msdcs.corp.example.test' -Type SRV -Server 192.168.56.10
```

**Current blocker:** the last recorded `Test-NetConnection` returned `TcpTestSucceeded: False` and `DestinationHostUnreachable`. Follow [troubleshooting.md](troubleshooting.md) before continuing.

**When connectivity is repaired**: On CLIENT01, open `sysdm.cpl` → Computer Name → Change → Domain `corp.example.test`; use authorized lab domain administrator credentials and reboot. Verify domain logon and policy using `whoami` and `gpresult /r`. Do not mark these tasks complete until tested.
