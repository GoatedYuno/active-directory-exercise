#Requires -Modules ActiveDirectory, DnsServer
<#
.SYNOPSIS
    Legt OU-Struktur, Computerkonten und DNS-Einträge für die Domäne an.
.DESCRIPTION
    Auf dem ersten Domain Controller als Domänen-Admin ausführen.
    Bereits vorhandene Objekte führen zum Abbruch, das Skript ist für
    eine frische Domäne gedacht.
#>
[CmdletBinding()]
param(
    [string]$Domain  = "corp.internal",
    [string]$RootOU  = "Corp",
    [string]$Network = "10.10.10",
    [hashtable]$Clients = @{ CL1 = 21; CL2 = 22 }
)

$ErrorActionPreference = "Stop"
$baseDN = (Get-ADDomain -Identity $Domain).DistinguishedName
$rootDN = "OU=$RootOU,$baseDN"
$compOU = "OU=Computer,$rootDN"

New-ADOrganizationalUnit -Name $RootOU -Path $baseDN
foreach ($ou in "Benutzer", "Gruppen", "Computer") {
    New-ADOrganizationalUnit -Name $ou -Path $rootDN
}

$octets      = $Network.Split(".")
$reverseZone = "$($octets[2]).$($octets[1]).$($octets[0]).in-addr.arpa"
if (-not (Get-DnsServerZone -Name $reverseZone -ErrorAction SilentlyContinue)) {
    Add-DnsServerPrimaryZone -NetworkId "$Network.0/24" -ReplicationScope Domain
}

foreach ($client in $Clients.GetEnumerator()) {
    New-ADComputer -Name $client.Key -Path $compOU
    Add-DnsServerResourceRecordA -ZoneName $Domain -Name $client.Key `
        -IPv4Address "$Network.$($client.Value)"
    Add-DnsServerResourceRecordPtr -ZoneName $reverseZone -Name "$($client.Value)" `
        -PtrDomainName "$($client.Key).$Domain"
}

# Neue Computer landen künftig in der eigenen OU statt in CN=Computers
redircmp $compOU

Get-ADOrganizationalUnit -Filter * -SearchBase $rootDN | Select-Object Name, DistinguishedName
Get-ADComputer -Filter * -SearchBase $compOU | Select-Object Name, DistinguishedName
