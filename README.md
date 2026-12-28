# AD User Automation Tool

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
Get-ADGroup -Filter 'Name -like "GG_*"' | Select-Object Name```
