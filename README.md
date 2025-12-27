# Azure AD Permission Monitoring Script

## Overview
This project monitors high-privilege Azure AD directory roles and logs any additions or removals.

## Technologies Used
- PowerShell 7.x
- Microsoft Graph PowerShell SDK
- Azure AD

## Prerequisites
- Azure subscription
- PowerShell 7 installed
- Microsoft.Graph module

## Setup
1. Install Microsoft Graph module:
   Install-Module Microsoft.Graph -Scope CurrentUser

2. Authenticate:
   Connect-MgGraph -Scopes "RoleManagement.Read.Directory","Directory.Read.All"

## Running the Script
Run:
   .\Monitor-AADRoles.ps1

## Output
- audit.log: records role changes
- previous_state.json: stores last known state

## Scheduling
Use Windows Task Scheduler to run:
pwsh.exe -File "C:\AzureADRoleMonitor\Monitor-AADRoles.ps1"
