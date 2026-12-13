# Architecture and Network Design

## Lab topology

```mermaid
flowchart TB
  Host[Windows host - VirtualBox] --> Net[Host-only network 192.168.56.0/24]
  Net --> DC[DC01 - Windows Server 2025 - 192.168.56.10/24]
  Net --> Client[CLIENT01 - Windows 11 - 192.168.56.20/24]
  DC --> AD[AD DS: corp.example.test]
  DC --> DNS[DNS Server]
  Client -.->|DNS / Kerberos / LDAP after network repair| DC
```

| Component | Address | Role |
| --- | --- | --- |
| Host-only interface on laptop | 192.168.56.1/24 | Host access to lab |
| DC01 | 192.168.56.10/24 | Active Directory Domain Controller and DNS |
| CLIENT01 | 192.168.56.20/24 | Workstation awaiting domain join |
| Domain | corp.example.test | Isolated training namespace |

VirtualBox NAT was used for setup but disabled on DC01 after host-only networking was configured. CLIENT01 was temporarily placed on NAT during Windows 11 setup, then moved back to host-only. The latest test **failed**: the workstation could not reach DC01 on TCP/389.

**Networking principles:** Machines need distinct IPv4 addresses; here they share the same /24 subnet. CLIENT01 should use DC01 (192.168.56.10) for DNS. No default gateway is necessary for these isolated same-subnet VMs. This is a demonstration topology, not a resilient production AD deployment.

## Security and limitations

Host-only networking permits communication with the host OS; do not confuse it with complete air-gapped isolation. Production environments require carefully designed redundancy, security baselines, backups, monitoring, and dedicated network/firewall policies.
