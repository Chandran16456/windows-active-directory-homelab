<#
.SYNOPSIS
  Read-only inventory of OUs and training security groups.
.DESCRIPTION
  For fictional home-lab objects only; redact any real identities before sharing.
#>
[CmdletBinding()]
param(
    [string]$DomainDN = 'DC=corp,DC=example,DC=test'
)

Import-Module ActiveDirectory -ErrorAction Stop

Write-Host '=== Organizational Units ===' -ForegroundColor Cyan
Get-ADOrganizationalUnit -Filter * -SearchBase $DomainDN |
    Select-Object Name,DistinguishedName |
    Format-Table -AutoSize

Write-Host '=== Fictional training groups ===' -ForegroundColor Cyan
foreach ($name in @('IT-Support','HR-Staff','Finance-Staff')) {
    $group = Get-ADGroup -Identity $name -ErrorAction SilentlyContinue
    if ($null -eq $group) {
        Write-Host "PENDING: $name does not exist"
        continue
    }
    Write-Host "Group: $name"
    Get-ADGroupMember -Identity $group |
        Select-Object Name,ObjectClass |
        Format-Table -AutoSize
}

Write-Host '=== GPO verification hints ===' -ForegroundColor Cyan
Write-Host "Get-GPO -Name 'IT-Training-Policy'"
Write-Host "Get-GPInheritance -Target 'OU=IT,$DomainDN'"
