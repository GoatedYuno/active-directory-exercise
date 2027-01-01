#Requires -Modules ActiveDirectory
<#
.SYNOPSIS
    Legt pro Person ein Admin- und ein Benutzerkonto an.
.EXAMPLE
    .\new-domain-users.ps1 -People alice, bob, carol
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory)][string[]]$People,
    [string]$Domain = "corp.internal",
    [string]$RootOU = "Corp"
)

$ErrorActionPreference = "Stop"
$adDomain = Get-ADDomain -Identity $Domain
$ou       = "OU=Benutzer,OU=$RootOU,$($adDomain.DistinguishedName)"

# Über die SID statt über den Namen, damit es auf deutschen und englischen Servern läuft
$domainAdmins = Get-ADGroup -Identity "$($adDomain.DomainSID)-512"

foreach ($person in $People) {
    foreach ($type in "admin", "user") {
        $name = "$person-$type"
        New-ADUser -Name $name -SamAccountName $name `
            -UserPrincipalName "$name@$Domain" -Path $ou `
            -AccountPassword (Read-Host "Passwort für $name" -AsSecureString) `
            -Enabled $true
        if ($type -eq "admin") {
            Add-ADGroupMember -Identity $domainAdmins -Members $name
        }
    }
}

Get-ADUser -Filter * -SearchBase $ou -Properties PasswordLastSet |
    Select-Object Name, Enabled, PasswordLastSet
