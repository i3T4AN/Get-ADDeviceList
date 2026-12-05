# Parse only; never query the domain.
$tokens = $null
$errors = $null
$ast = [System.Management.Automation.Language.Parser]::ParseFile(
    (Join-Path $PSScriptRoot '../Get-ADDeviceList.ps1'), [ref]$tokens, [ref]$errors)
if ($errors.Count) { throw ($errors -join "`n") }
if ($null -eq $ast.ParamBlock) { throw 'Script must have a top-level param block.' }
if (@($ast.ParamBlock.Parameters.Name.VariablePath.UserPath).Count -ne 2) { throw 'Unexpected script parameters.' }
Write-Output 'PowerShell entrypoint parser fixture passed.'
