# Incident Runbook: CLIENT01 Cannot Contact DC01

**Status: OPEN (last confirmed evidence).**

## Incident facts

- Workstation: CLIENT01, `192.168.56.20/24`
- Intended domain controller: DC01, `192.168.56.10/24`
- Directory domain: `corp.example.test`
- Symptom: `Test-NetConnection 192.168.56.10 -Port 389` returned `TcpTestSucceeded: False`, ping failed with `DestinationHostUnreachable`.
- Root cause: **not established**. Do not claim a firewall or adapter fix without evidence.

## Layered troubleshooting checklist

1. **VM state:** confirm both VMs are running.
2. **Virtual networking:** verify the server's Adapter 2 and client's Adapter 1 both bind to the **same exact host-only network**, with cable connected.
3. **Windows link and IPs:** on each VM run:

```powershell
hostname
Get-NetAdapter | Format-Table Name,Status,InterfaceDescription
Get-NetIPAddress -AddressFamily IPv4 | Format-Table InterfaceAlias,IPAddress,PrefixLength
Get-NetRoute -AddressFamily IPv4 | Format-Table DestinationPrefix,NextHop,InterfaceAlias
```

4. **Neighbor resolution** from CLIENT01:

```powershell
ping 192.168.56.10
arp -a
Get-NetNeighbor -AddressFamily IPv4
```

A failed or absent neighbor entry can indicate an underlying virtual switch/network mismatch; it is not conclusive on its own.

5. **Domain Controller health** on DC01:

```powershell
Get-Service NTDS,DNS
Get-NetTCPConnection -LocalPort 389 -State Listen
Test-NetConnection 192.168.56.10 -Port 389
```

6. **Firewall:** review Windows Firewall rules, profiles, and logs **without switching off the firewall globally**. A host-unreachable message often indicates lower-layer connectivity problems before LDAP application troubleshooting.
7. **DNS:** only after connectivity works, validate DNS on CLIENT01:

```powershell
Get-DnsClientServerAddress -AddressFamily IPv4
Resolve-DnsName -Name '_ldap._tcp.dc._msdcs.corp.example.test' -Type SRV -Server 192.168.56.10
```

TCP/389 success alone is not sufficient for Active Directory operation. Domain joining requires additional services and ports.

## Resolution / postmortem template

- Date and time:
- Observation:
- Hypothesis:
- Actual cause:
- Change approved / performed:
- Verification output:
- Follow-up:

Only mark resolved after CLIENT01 can reach DC01, DNS discovery works, and the domain joining tests pass.
