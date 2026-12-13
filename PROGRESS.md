# Project Progress & Evidence Tracker

Keep this file factual. Do not mark a task complete until you've tested it and collected evidence.

| Milestone | Status | Evidence to include |
| --- | --- | --- |
| Windows Server 2025 GUI installation | Verified | Sanitized Server Manager screenshot |
| Server renamed to DC01 | Verified | `hostname` output |
| Server static IP 192.168.56.10/24 | Verified | `Get-NetIPAddress` result |
| AD DS and DNS installed | Verified | Server Manager role summary |
| First domain created: corp.example.test | Verified | `Get-ADDomain` screenshot/output |
| CLIENT01 Windows 11 installed | Verified | Sanitized desktop screenshot |
| CLIENT01 static IP 192.168.56.20/24 | Verified | `Get-NetIPAddress` result |
| Reach DC01 LDAP from CLIENT01 | **Blocked** | Latest test was TCP/389=False, DestinationHostUnreachable |
| Verify AD DNS SRV discovery from CLIENT01 | Pending | `Resolve-DnsName` result |
| IT, HR, Finance OUs | Verify | Sanitized ADUC tree or `Get-ADOrganizationalUnit` |
| Fictional users and groups | Verify | Sanitized ADUC or `Get-ADGroupMember` |
| IT-Training-Policy | Verify | `Get-GPO` and `Get-GPInheritance` |
| CLIENT01 domain join | Pending | `systeminfo` / system properties, sanitized |
| Domain employee sign-in | Pending | `whoami` showing fictional user |
| User-targeted GPO applied | Pending | `gpresult /r` (redact identifiers) |

## Work log template

| Date | Task | Observation | Root cause (if known) | Change made | Verification | Status |
| --- | --- | --- | --- | --- | --- | --- |
| YYYY-MM-DD | CLIENT01 → DC01 LDAP | TCP/389 failed | Not established | None yet | `Test-NetConnection` | Investigating |

When an issue is resolved, note the actual cause, exact mitigation, test outcome, and any follow-up required.