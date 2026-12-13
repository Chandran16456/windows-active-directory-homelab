# Windows Server 2025 & Active Directory Home Lab

> A hands-on enterprise systems administration lab using **Windows Server 2025**, **Active Directory Domain Services (AD DS)**, **DNS**, **Windows 11**, **PowerShell**, and **Oracle VirtualBox**.

![Project status](https://img.shields.io/badge/Status-In%20Progress-yellow) ![Environment](https://img.shields.io/badge/Environment-Home%20Lab-blue) ![Platform](https://img.shields.io/badge/Windows%20Server-2025-blue)

## Overview

This project demonstrates the design, setup, and troubleshooting of a small Windows enterprise environment. It uses two virtual machines to simulate a domain controller and an employee workstation being prepared for domain joining. The goal is to develop practical skills in identity management, Windows networking, system administration, Group Policy, and incident troubleshooting.

**This is an educational lab, not a production deployment.** All user accounts should be fictional and all IP addresses are for an isolated practice network.

## Architecture

```mermaid
flowchart TB
    H[Windows laptop / Oracle VirtualBox]
    N[VirtualBox host-only network<br/>192.168.56.0/24]
    D[DC01<br/>Windows Server 2025<br/>192.168.56.10/24<br/>AD DS + DNS]
    C[CLIENT01<br/>Windows 11 Pro<br/>192.168.56.20/24]
    H --> N
    N --- D
    N --- C
    D -. "Domain authentication / DNS / GPO\n(connectivity under investigation)" .-> C
```

The domain controller's original NAT adapter was disabled for the isolated lab. Both VMs are intended to use the same VirtualBox host-only network. The client points to **DC01 (192.168.56.10)** for DNS. IP addresses are unique, while both machines use the **/24** subnet.

## Environment

| Component | Configuration |
| --- | --- |
| Host hypervisor | Oracle VirtualBox |
| Domain controller | DC01 — Windows Server 2025 Desktop Experience |
| Active Directory domain | `corp.example.test` |
| Short domain name | `CORP` |
| Server IP | `192.168.56.10/24` |
| Client | CLIENT01 — Windows 11 (Pro required for traditional domain join) |
| Client IP | `192.168.56.20/24` |
| Client DNS | `192.168.56.10` |
| Virtual networking | Host-only adapter, `192.168.56.0/24` |

## Lab progress

**Verified from the lab walkthrough:**

- [x] Installed Windows Server 2025 with Desktop Experience in VirtualBox.
- [x] Renamed the server to `DC01`.
- [x] Installed AD DS and DNS and promoted DC01 to a domain controller.
- [x] Confirmed domain details using `Get-ADDomain` (`corp.example.test`).
- [x] Configured the server host-only IP `192.168.56.10/24`.
- [x] Installed Windows 11 as `CLIENT01`.
- [x] Confirmed client IP `192.168.56.20/24`.

**In progress / evidence not yet verified:**

- [ ] Verify both VMs can reach each other on the host-only network.
- [ ] Verify LDAP TCP/389 from CLIENT01. Last documented client test: `TcpTestSucceeded: False` and `DestinationHostUnreachable`.
- [ ] Verify AD DNS discovery from CLIENT01.
- [ ] Confirm IT, HR, and Finance OUs, user accounts, and security groups exist.
- [ ] Confirm `IT-Training-Policy` is configured and linked to the IT OU.
- [ ] Join CLIENT01 to `corp.example.test` and verify a domain user sign-in.
- [ ] Verify GPO application using `gpresult` from CLIENT01.

See [PROGRESS.md](PROGRESS.md) for evidence expectations and next steps.

## Skills demonstrated

- **Windows Server:** installation, administration, Server Manager, PowerShell.
- **Active Directory:** new forest/domain deployment, domain controller verification, identity management foundations.
- **Networking:** IPv4 addressing, `/24` subnet, VirtualBox host-only networking, DNS client configuration.
- **Troubleshooting:** network reachability, LDAP TCP/389 testing, layered fault isolation, documentation.
- **Automation:** reusable, read-only PowerShell diagnostic scripts included in this repository.

## Repository guide

| Location | Purpose |
| --- | --- |
| [`docs/architecture.md`](docs/architecture.md) | Network design and why each component exists |
| [`docs/setup-guide.md`](docs/setup-guide.md) | Lab setup and verification commands |
| [`docs/active-directory.md`](docs/active-directory.md) | OU, user, group, and Group Policy lab |
| [`docs/troubleshooting.md`](docs/troubleshooting.md) | Incident notes and diagnostic workflow |
| [`docs/learning-roadmap.md`](docs/learning-roadmap.md) | Future training aligned to SysAdmin responsibilities |
| [`scripts/`](scripts/) | Read-only PowerShell health and inventory checks |
| [`assets/screenshots/`](assets/screenshots/) | Add **redacted** screenshots as evidence |

## Run the diagnostic scripts

Run PowerShell **inside the appropriate virtual machine**, from a folder containing the cloned repository. These scripts do not change configuration.

```powershell
# On DC01 (PowerShell, preferably elevated):
.\scripts\check-domain-controller.ps1

# On CLIENT01:
.\scripts\check-client-connectivity.ps1

# On DC01 after Active Directory is available:
.\scripts\audit-ad-objects.ps1
```

If PowerShell blocks unsigned scripts, review your execution policy and use your organization's approved script execution method. Never weaken production security policies merely to run this lab.

## Sample incident — CLIENT01 cannot reach DC01

- **Symptom:** `Test-NetConnection 192.168.56.10 -Port 389` returns `TcpTestSucceeded: False` and `DestinationHostUnreachable`.
- **Known:** CLIENT01 is configured as `192.168.56.20/24`.
- **Investigation:** verify DC01 VM is running; check both VirtualBox host-only adapter assignments and cable state; verify DC01's `192.168.56.10/24` address and active route; inspect neighbor resolution, local Windows Firewall, and AD DS health.
- **Status:** **Open / unresolved in the recorded walkthrough.** Don't claim this was resolved until a successful test is captured.

More detail: [Troubleshooting runbook](docs/troubleshooting.md).

## Evidence and security

Before publishing evidence, remove passwords, recovery keys, credentials, tokens, personal account details, real employee records, or other sensitive metadata. Use fictional accounts, and redact real identifiers in screenshots. **Never commit VMs, installation ISOs, VM disks, snapshots, or private certificates/keys.** See [screenshot guidelines](assets/screenshots/README.md) and [`.gitignore`](.gitignore).

## Next milestone

Resolve the host-only network reachability issue, verify DNS/LDAP, join CLIENT01 to `corp.example.test`, sign in using a fictional domain account, and validate a user-targeted Group Policy.

---

*Built as a learning portfolio for Windows Systems Administrator, Infrastructure Support, and Cloud Systems Administrator roles. The completed/ongoing status reflects the actual lab walkthrough rather than a simulated production claim.*