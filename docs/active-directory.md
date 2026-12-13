# Active Directory: Organizational Units, Users and Groups

This page is a **practice runbook**. The domain deployment is verified, but screenshots/output proving the test OUs, users, groups and GPO were created have not yet been supplied.

## Planned fictional structure

```text
corp.example.test
├── IT (OU)
│   ├── john.smith (user)
│   └── IT-Support (global security group)
├── HR (OU)
│   ├── sarah.lee (user)
│   └── HR-Staff (global security group)
└── Finance (OU)
    ├── michael.brown (user)
    └── Finance-Staff (global security group)
```

OUs contain and organize directory objects, support policy scoping, and allow administrative delegation. Security groups are used for permission assignment; membership alone does not grant access to resources.

## ADUC hands-on steps

Open Server Manager → Tools → Active Directory Users and Computers (`dsa.msc`). Under `corp.example.test`, create the IT, HR and Finance OUs, keeping protection against accidental deletion enabled. Within each OU create the fictional user and global security group. Use strong **unique** lab passwords, require change at next logon as appropriate, and add users to the corresponding groups.

## Verification on DC01

```powershell
Get-ADOrganizationalUnit -Filter * | Select-Object Name,DistinguishedName
Get-ADUser -Identity 'john.smith' -ErrorAction Stop
Get-ADGroupMember -Identity 'IT-Support'
Get-ADPrincipalGroupMembership -Identity 'john.smith' | Select-Object Name
```

## Planned training Group Policy

In Group Policy Management (`gpmc.msc`), create a GPO named `IT-Training-Policy` linked to the **IT OU**. For a lab-only demonstration, enable User Configuration → Policies → Administrative Templates → Control Panel → Prohibit access to Control Panel and PC settings.

```powershell
Get-GPO -Name 'IT-Training-Policy'
Get-GPInheritance -Target 'OU=IT,DC=corp,DC=example,DC=test'
```

The GPO's existence and link do **not** prove client-side application. After joining CLIENT01, sign in with an in-scope domain account and run `gpresult /r` to verify.
