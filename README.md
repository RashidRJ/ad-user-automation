# AD User Authentication Automation Tool

My goal on this project is to create AD users from a CSV file using a PowerShell script, allowing me to add a goroup of new hires takes one command instead of lots of manually clicking.

It runs against the domain from my [IT support home lab](https://github.com/RashidRJ/it-support-homelab) (`lab.local`).

## Progress

- [x] CSV format and test files
- [ ] Main script
- [ ] Logging and error handling
- [ ] Password resets and extras

## Before Running It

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
ad-user-auto-auth/
├── README.md
├── .gitignore
├── data/
│   ├── users.csv     
│   └── users-with-errors.csv  
├── scripts/                  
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
| `FirstName`, `LastName`, or `OU` is blank | Fails that row, logs an ERROR, keeps going |
| `Username` is blank | Builds one (first initial + last name, lowercase) |
| Username already exists | Skips the row and logs a WARNING |
| Username is longer than 20 characters | Fails that row and logs an ERROR |
| OU doesn't exist | Fails that row and logs an ERROR |
| A group doesn't exist | Still creates the user, and logs a WARNING for that group |
| Extra spaces around a value | Trims them |
| Same CSV run twice | The second run skips everyone, so it is safe to repeat |

---

## Test Files

**`data/users.csv`** has six new hires. Expected result: **6 created, 0 skipped, 0 failed.** One row has a blank username, to test the username builder.

**`data/users-with-errors.csv`** has seven rows that each test a problem:

| Row | What it tests | Expected result |
|---|---|---|
| Lena Fischer | A normal user | Created |
| Omar | No last name | Failed |
| Lars Fischer | Same username as Lena | Skipped |
| Hana Kimura | OU `Finance` doesn't exist | Failed |
| Ravi Menon | Group `GG_Marketing` doesn't exist | Created, with a warning |
| Bartholomew Featherstonehaugh | Username over 20 characters | Failed |
| Tomas Reyes | Extra spaces around the values | Created (spaces trimmed) |

Expected summary: **3 created, 1 skipped, 3 failed.**

---
