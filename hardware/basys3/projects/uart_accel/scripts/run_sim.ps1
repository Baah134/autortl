# System simulation of the UART command accelerator with xsim. Fails unless
# the testbench prints PASS.
#   powershell -File scripts/run_sim.ps1 [-Router path] [-Out build/sim] [-Commands 1500] [-Seed 1] [-Wrong]
# -Router selects the cmd_router source (default rtl/cmd_router.v, the
# harness-built router). -Wrong checks against the wrong model and must FAIL.
param(
    [string]$Router = "",
    [string]$Out = "",
    [int]$Commands = 1500,
    [int]$Seed = 1,
    [switch]$Wrong,
    [string]$Vivado = "C:\AMDDesignTools\2025.2\Vivado\bin"
)
$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $PSScriptRoot
$basys = Split-Path -Parent (Split-Path -Parent $root)
$repo = Split-Path -Parent (Split-Path -Parent $basys)
if (-not $Router) { $Router = Join-Path $root "rtl\cmd_router.v" }
if (-not $Out) { $Out = Join-Path $root "build\sim" }
New-Item -ItemType Directory -Force $Out | Out-Null
$Out = (Resolve-Path -LiteralPath $Out).ProviderPath

$vecArgs = @((Join-Path $PSScriptRoot "make_vectors.py"), $Out, "--commands", $Commands, "--seed", $Seed)
if ($Wrong) { $vecArgs += "--wrong" }
& python @vecArgs
if ($LASTEXITCODE -ne 0) { throw "make_vectors.py failed" }

$sources = @((Join-Path $basys "uart_echo\rtl\uart_rx.v"), (Join-Path $basys "uart_echo\rtl\uart_tx.v"),
             (Join-Path $basys "harness_winners\rtl\shell_fifo.v"),
             (Join-Path $repo "evidence\2026-10-30\explore-tier4-02\run\crc16_stream_build\crc16_stream_best.v"),
             (Join-Path $repo "evidence\2026-11-02\fir16-ooc-02\run\fir16_sym_best.v"),
             (Resolve-Path -LiteralPath $Router).ProviderPath,
             (Join-Path $root "rtl\uart_accel_top.v"),
             (Join-Path $root "sim\tb_uart_accel_top.v")) | ForEach-Object { $_.Replace('\', '/') }

Push-Location -LiteralPath $Out
try {
    $ErrorActionPreference = "Continue"
    & "$Vivado\xvlog.bat" @sources *> xvlog.txt
    if ($LASTEXITCODE -ne 0) { throw "xvlog failed; see $Out\xvlog.txt" }
    & "$Vivado\xelab.bat" tb_uart_accel_top -s snap_accel -debug off *> xelab.txt
    & "$Vivado\xsim.bat" snap_accel -R *> xsim.txt
    Select-String -Path xsim.txt -Pattern "^stimulus words" | ForEach-Object { $_.Line }
    $verdict = Select-String -Path xsim.txt -Pattern "^(PASS|FAIL)" | Select-Object -Last 1
    $line = if ($verdict) { $verdict.Line } else { "FAIL: no verdict (see xelab.txt)" }
    $line
} finally {
    Pop-Location
}
if ($line -notmatch "^PASS") { throw "simulation failed" }
