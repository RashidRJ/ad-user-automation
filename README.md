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
