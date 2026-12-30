# settings

#Requires -RunAsAdministrator
#Requires -Modules ActiveDirectory

[CmdletBinding(SupportsShouldProcess)]
param(
    [string]$CsvPath = "$PSScriptRoot\..\data\users.csv",
    [int]$Row = 1
)

$ErrorActionPreference = 'Stop'


#read a row

$rows = @(Import-Csv -Path $CsvPath)
if ($Row -lt 1 -or $Row -gt $rows.Count) {
    throw "Row $Row doesn't exist. The CSV has $($rows.Count) rows."
}
$person = $rows[$Row - 1]

$first    = "$($person.FirstName)".Trim()
$last     = "$($person.LastName)".Trim()
$username = "$($person.Username)".Trim()
$ouName   = "$($person.OU)".Trim()

if (-not $first -or -not $last -or -not $ouName) {
    throw "Row $Row needs FirstName, LastName and OU."
}
if (-not $username) {
    $username = ($first.Substring(0, 1) + $last).ToLower()
}



# check AD

$ou = @(Get-ADOrganizationalUnit -Filter "Name -eq '$ouName'")
if ($ou.Count -ne 1) {
    throw "Expected one OU named '$ouName', found $($ou.Count)."
}
if (Get-ADUser -Filter "SamAccountName -eq '$username'") {
    Write-Warning "$username already exists. Skipped."
    return
}


#create user

if ($PSCmdlet.ShouldProcess($username, "Create user in $($ou[0].DistinguishedName)")) {
    $password = Read-Host "Temporary password for $username" -AsSecureString

    $newUser = @{
        Name                  = "$first $last"
        DisplayName           = "$first $last"
        GivenName             = $first
        Surname               = $last
        SamAccountName        = $username
        UserPrincipalName     = "$username@lab.local"
        Department            = "$($person.Department)".Trim()
        Title                 = "$($person.Title)".Trim()
        Path                  = $ou[0].DistinguishedName
        AccountPassword       = $password
        ChangePasswordAtLogon = $true
        Enabled               = $true
    }
    New-ADUser @newUser
    Write-Host "Created $username in $($ou[0].DistinguishedName)"
}
