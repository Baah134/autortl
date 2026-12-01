param([string]$RunningFile)
# Per-process "system required" request (released when this process exits); no power settings change.
Add-Type -Name P -Namespace W -MemberDefinition '[DllImport("kernel32.dll")] public static extern uint SetThreadExecutionState(uint f);'
$flags = [Convert]::ToUInt32("80000001", 16)  # ES_CONTINUOUS | ES_SYSTEM_REQUIRED
[W.P]::SetThreadExecutionState($flags) | Out-Null
while (Test-Path -LiteralPath $RunningFile) { Start-Sleep -Seconds 60 }
