# i3T4AN (Ethan Blair)
# Project: Get-ADDeviceList
# File: Get-ADDeviceList.ps1
# First tracked: 2025-10-21

param(
    [string]$OU,
    [string]$CSVpath
)

# CONFIG BLOCK
$config = @{
    DebugMode        = $true
    DomainName       = "#INSERT_DOMAIN_HERE"
    BaseOU           = "OU=#INSERT_BASE_OU_HERE,DC=#INSERT_DC1_HERE,DC=#INSERT_DC2_HERE,DC=#INSERT_DC3_HERE"
    DefaultCSVFolder = "#INSERT_DEFAULT_PATH_HERE"
}

$debug    = $config.DebugMode
$domain   = $config.DomainName
$baseOU   = $config.BaseOU
$today    = Get-Date -Format 'yyyyMMdd'

if ($OU) {
    $targetOU = "OU=$OU,$baseOU"
} else {
    $targetOU = $baseOU
}

if ($CSVpath) {
    if ($CSVpath -match '\.csv$') {
        $outputCSV = $CSVpath
    } else {
        $fileName = if ($OU) { "${today}_${OU}_DeviceList.csv" } else { "${today}_DeviceList.csv" }
        $outputCSV = Join-Path $CSVpath $fileName
    }
} else {
    $fileName = if ($OU) { "${today}_${OU}_DeviceList.csv" } else { "${today}_DeviceList.csv" }
    $outputCSV = Join-Path $config.DefaultCSVFolder $fileName
}

# FUNCTION BLOCK
function Get-ADComputers {
    param(
        [Parameter(Mandatory)]
        [string]$Server,
        [Parameter(Mandatory)]
        [string]$SearchBase,
        [string]$SearchScope  = 'Subtree',
        [string]$Filter       = '*',
        [string[]]$Properties = @('OperatingSystem','LastLogonDate','Enabled')
    )

    $params = @{
        Server      = $Server
        SearchBase  = $SearchBase
        SearchScope = $SearchScope
        Filter      = $Filter
        Properties  = $Properties
    }

    Get-ADComputer @params -ErrorAction Stop | Select-Object Name, DistinguishedName, OperatingSystem, LastLogonDate, Enabled
}

function Export-DeviceList {
    param($Computers, [string]$Path)
    $Computers | Export-Csv -LiteralPath $Path -NoTypeInformation -ErrorAction Stop
}

# EXECUTION BLOCK
if ($debug) {
    Write-Host "`n[DEBUG MODE ON]"
    Write-Host "Domain: $domain"
    Write-Host "Target OU: $targetOU"
    Write-Host "CSV path: $outputCSV`n"
}

try {
    $computers = Get-ADComputers -Server $domain -SearchBase $targetOU
}
catch {
    Write-Error "Unable to query the requested device list: $_"
    exit 1
}

if ($debug) {
    $computers | Format-Table -AutoSize
    Write-Host "`n(No CSV file was created. Debug mode is ON.)"
}
else {
    try {
        Export-DeviceList -Computers $computers -Path $outputCSV
        Write-Host "Device list exported to $outputCSV"
    }
    catch {
        Write-Error "Device list export failed: $_"
        exit 1
    }
}
