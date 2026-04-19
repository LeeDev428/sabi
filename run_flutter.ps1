param(
    [Parameter(ValueFromRemainingArguments = $true)]
    [string[]]$FlutterArgs
)

$puroPath = "$env:LOCALAPPDATA\Microsoft\WinGet\Packages\pingbird.Puro_Microsoft.Winget.Source_8wekyb3d8bbwe\puro.exe"

if (-not (Test-Path $puroPath)) {
    Write-Error "Puro executable not found at $puroPath"
    exit 1
}

& $puroPath -e stable flutter @FlutterArgs
