# AD User Creation Automation Tool

My goal on this project is to create AD users from a CSV file using a PowerShell script so adding a group of new hires takes one command instead of lots of manually clicking.

It runs against the domain from my [IT support home lab](https://github.com/RashidRJ/it-support-homelab) (`lab.local`).


## To Check Before Running

- DC01 is running with AD (`lab.local`)
- The script is run in `PowerShell` as admin on `DC01`
- `Employees` and `IT` OUs exist
- `GG_Sales`, `GG_IT_Admins` groups exist


Check by running:
```powershell
Get-ADOrganizationalUnit -Filter * | Select-Object Name
Get-ADGroup -Filter 'Name -like "GG_*"' | Select-Object Name
```

---

## CSV Format

The CSV has these rows and cols:

| Column | Required? | Example | Notes |
|---|---|---|---|
| `FirstName` | Yes | `Maria` | |
| `LastName` | Yes | `Lopez` | |
| `Username` | No | `mlopez` | If blank, script should build one for user |
| `Department` | No | `Sales` | Saved on account |
| `Title` | No | `Sales Associate` | Saved on account |
| `OU` | Yes | `Employees` | Existing OUs |
| `Groups` | No | `GG_Sales` | Existing groups |

No passwords used.

Example row:

```
FirstName,LastName,Username,Department,Title,OU,Groups
Maria,Lopez,mlopez,Sales,Sales Associate,Employees,GG_Sales
```

---

## Current File System

```
ad-user-automation/
├── README.md
├── .gitignore
├── data/
│   ├── users.csv
│   └── users-with-errors.csv
├── images/
│   ├── five-test-output.png
│   ├── john-locked-out.png
│   └── unlock-tests.png
├── scripts/
│   ├── unlock-user.ps1
│   └── user-from-csv.ps1
└── logs/                
```

---
## What the Script Does
- Main steps:
    - Import users from CSV
    - Make checks on required fields
    - Create user in OU from CSV
    - Assign name, title, etc... (`username@lab.local`)
    - Set temp password
    - Add user to listed group
- Logging and Error Handling
    - Logs every action to log file in `logs/`
    - Throw exceptions
    - Checks rows before creation
    - Prints summary
---

## What Happens in Each Situation

| Situation | What the script does |
|---|---|
| `FirstName`, `LastName`, or `OU` is blank | Fails row, logs error, keeps going |
| `Username` is blank | Builds one (first initial + last name) |
| Username already exists | Skips row and logs warning |
| Username is longer than 20 characters | Fails row and logs error |
| OU doesn't exist | Fails row and logs error|
| A group doesn't exist | Still creates user and logs warning for group |
| Extra spaces around a value | Trims them |
| Same CSV run twice | Second run skips everyone |

---

## Test Files

*`data/users.csv`* has six new hires. 
Expected: 6 created, 0 skipped, 0 failed. 
One row has a blank username, to test the username builder.

*`data/users-with-errors.csv`* has seven rows that each test a problem:

| Row | What it tests | Expected result |
|---|---|---|
| Lena Fischer | A normal user | Created |
| Omar | No last name | Failed |
| Lars Fischer | Same username as Lena | Skipped |
| Hana Kimura | OU `Finance` doesn't exist | Failed |
| Ravi Menon | `GG_Marketing` doesn't exist | Created with warning |
| Bartholomew Featherstonehaugh | Username over 20 characters | Failed |
| Tomas Reyes  | Extra spaces around the values | Created with spaces trimmed |

Expected: 3 created, 1 skipped, 3 failed

---


## Creating AD User From CSV

The goal of this first version was to create one AD user from a single row of the CSV, in the right OU on `DC01`, before running it on the whole file.
 
### How it works
 
- Reads one row from `data/users.csv` (the first row, unless `-Row` says otherwise)
- Trims extra spaces and stops if `FirstName`, `LastName`, or `OU` is blank
- Builds the username if it's blank (first initial + last name)
- Looks up the OU in AD and stops if it doesn't exist
- Skips the row if the username already exists
- Asks for a temporary password while running, so no password is ever saved in the repo
- Creates the user who chooses their password at first sign-in
 
This version doesn't add the user to the groups in the CSV yet.
 
### How to run it
 
On `DC01`, in PowerShell as admin, from the project folder:
 
```powershell
# Dry run, shows what would happen without changing anything
.\scripts\user-from-csv.ps1 -WhatIf
 
# Create the user in the first row
.\scripts\user-from-csv.ps1
 
# Pick another row
.\scripts\user-from-csv.ps1 -Row 6
```
 
### Tests
 
| Test | Result |
|---|---|
| Dry run on row 1 | Showed `mlopez` going into `Employees`, nothing created |
| Real run on row 1 | Created `mlopez` in `Employees`, enabled, with department and title |
| Same run again | Warned that `mlopez` already exists and skipped it |
| Dry run on row 6 (blank username) | Built `pnair` for the `IT` OU |
| Row with an OU that doesn't exist | Stopped because there is no `Finance` OU |
 
### Verification
 
```powershell
Get-ADUser mlopez -Properties Department, Title
```
 
![PowerShell output of all five tests](images/five-test-output.png)
 
### Issue I ran into
`DC01` kept crashing when I pasted my entire script into it. To get around this, I wrote the script on my PC, pushed it to GitHub, then  downloaded the repo onto `DC01` with `Invoke-WebRequest`. This also meant the script ran as a file, which it needs to find the CSV.
 
---

 
## Unlocking an AD Account
 
`scripts/unlock-user.ps1` unlocks one locked account and checks that it worked.
 
### How it works
 
- Searches for the account and stops if it doesn't exist
- Warns and does nothing if the account isn't locked
- Unlocks the account, then checks it again before saying it worked
 
### How to run it
 
On `DC01`, in PowerShell as admin, from the project folder:
 
```powershell
# Dry run, the account stays locked
.\scripts\unlock-user.ps1 JohnSmith32 -WhatIf
 
# Unlock the account
.\scripts\unlock-user.ps1 JohnSmith32
```
 
### Tests
 
I locked `John Smith` out on `CLIENT01` by entering the wrong password a few times, then ran the script on `DC01`.
 
![John Smith locked out on CLIENT01](images/john-locked-out.png)
 
| Test | Result |
|---|---|
| Dry run | Showed the unlock for `JohnSmith32` without doing it |
| Real run | Unlocked `JohnSmith32` |
| Same run again | Warned that `JohnSmith32` isn't locked out |
 
![output of unlock tests](images/unlock-tests.png)
 
### Issue I ran into
`DC01` couldn't find `unlock-user.ps1` after I downloaded the repo. I hadn't unzipped the new download, so I was still in the old copy of the project. Running `Expand-Archive` with `-Force` replaced it with the new one.
 
---
 