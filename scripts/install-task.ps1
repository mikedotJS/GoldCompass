# Windows counterpart of the launchd job: registers (or with -Uninstall removes) the scheduled task of scripts/update_data.py.
# Daily 09:30 (run late if missed) plus an hourly wake-up that only retries a pending deploy/push; pythonw = no window.
# Normal priority on purpose: the default of Task Scheduler (below normal, low I/O) slows the test suite past its timeout.
# Log: %LOCALAPPDATA%\GoldCompass\Logs\data-update.log
param([switch]$Uninstall)
$ErrorActionPreference = 'Stop'
$name = 'GoldCompass data update'
if ($Uninstall) { Unregister-ScheduledTask -TaskName $name -Confirm:$false; return }
$repo = Split-Path $PSScriptRoot
$action = New-ScheduledTaskAction -Execute (Get-Command pythonw.exe).Source -Argument "-X utf8 `"$repo\scripts\update_data.py`"" -WorkingDirectory $repo
$triggers = (New-ScheduledTaskTrigger -Daily -At '09:30'),
            (New-ScheduledTaskTrigger -Once -At (Get-Date).Date -RepetitionInterval (New-TimeSpan -Hours 1))
$settings = New-ScheduledTaskSettingsSet -StartWhenAvailable -MultipleInstances IgnoreNew -ExecutionTimeLimit (New-TimeSpan -Hours 1) `
    -Priority 5 -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries
$principal = New-ScheduledTaskPrincipal -UserId ([Security.Principal.WindowsIdentity]::GetCurrent().Name) -LogonType Interactive
Register-ScheduledTask -TaskName $name -Action $action -Trigger $triggers -Settings $settings -Principal $principal -Force
