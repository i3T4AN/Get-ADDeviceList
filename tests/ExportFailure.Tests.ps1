# i3T4AN (Ethan Blair)
# Project: Get-ADDeviceList
# File: tests/ExportFailure.Tests.ps1
# First tracked: 2026-12-31

# Only load the pure export helper; no AD command is executed.
$tokens = $null
$errors = $null
$ast = [System.Management.Automation.Language.Parser]::ParseFile(
    (Join-Path $PSScriptRoot '../Get-ADDeviceList.ps1'), [ref]$tokens, [ref]$errors)
if ($errors.Count) { throw ($errors -join "`n") }
$fn = $ast.Find({ param($node)
    $node -is [System.Management.Automation.Language.FunctionDefinitionAst] -and $node.Name -eq 'Export-DeviceList'
}, $true)
. ([scriptblock]::Create($fn.Extent.Text))
$missingDirectory = Join-Path ([System.IO.Path]::GetTempPath()) ([guid]::NewGuid().ToString())
$threw = $false
try { Export-DeviceList -Computers ([pscustomobject]@{ Name='Fixture' }) -Path (Join-Path $missingDirectory 'report.csv') }
catch { $threw = $true }
if (-not $threw) { throw 'Export to a nonexistent directory must fail.' }
Write-Output 'Export error fixture passed.'
