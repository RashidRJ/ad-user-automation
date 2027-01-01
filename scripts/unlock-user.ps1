# settings

#Requires -RunAsAdministrator
#Requires -Modules ActiveDirectory

[CmdletBinding(SupportsShouldProcess)]
param(
    [Parameter(Mandatory)]
    [string]$Username
)

$ErrorActionPreference = 'Stop'


# find the account

$user = Get-ADUser $Username -Properties LockedOut
if (-not $user.LockedOut) {
    Write-Warning "$Username isn't locked out. Nothing to do."
    return
}


# unlock it, then check

if ($PSCmdlet.ShouldProcess($Username, "Unlock account")) {
    Unlock-ADAccount $Username

    $user = Get-ADUser $Username -Properties LockedOut
    if ($user.LockedOut) {
        throw "$Username is still locked out."
    }
    Write-Host "Unlocked $Username"
}