param (
    [string]$StateFile = "C:\AzureADRoleMonitor\previous_state.json",
    [string]$LogFile   = "C:\AzureADRoleMonitor\audit.log"
)

if (!(Test-Path "C:\AzureADRoleMonitor")) {
    New-Item -ItemType Directory -Path "C:\AzureADRoleMonitor"
}

if (-not (Get-MgContext)) {
    Connect-MgGraph -Scopes "RoleManagement.Read.Directory","Directory.Read.All"
}

$HighPrivRoles = @(
    "Global Administrator",
    "Privileged Role Administrator",
    "Security Administrator"
)

$roles = Get-MgDirectoryRole
$targetRoles = $roles | Where-Object {
    $HighPrivRoles -contains $_.DisplayName
}

$currentState = foreach ($role in $targetRoles) {
    $members = Get-MgDirectoryRoleMember -DirectoryRoleId $role.Id
    foreach ($member in $members) {
        [PSCustomObject]@{
            RoleName  = $role.DisplayName
            MemberId = $member.Id
        }
    }
}

if (Test-Path $StateFile) {
    $previousState = Get-Content $StateFile | ConvertFrom-Json
} else {
    $previousState = @()
}

$changes = Compare-Object `
    -ReferenceObject $previousState `
    -DifferenceObject $currentState `
    -Property RoleName, MemberId `
    -PassThru

foreach ($change in $changes) {
    $action = if ($change.SideIndicator -eq "=>") { "ADDED" } else { "REMOVED" }
    "$(Get-Date) | $action | $($change.RoleName) | $($change.MemberId)" |
        Out-File -Append $LogFile
}

$currentState | ConvertTo-Json | Set-Content $StateFile
