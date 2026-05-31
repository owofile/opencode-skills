param(
    [string]$DataPath = "$PSScriptRoot\data.json",
    [string]$LastReportPath = "$PSScriptRoot\last_report.json"
)

function Get-ProcessRiskLevel {
    param(
        [string]$Path,
        [string]$SignatureStatus,
        [bool]$IsSystemPath
    )

    $riskLevel = "low"
    $riskReasons = @()

    if ($IsSystemPath) {
        return @{ Level = $riskLevel; Reasons = $riskReasons }
    }

    $suspiciousPaths = @(
        $env:TEMP,
        "$env:LOCALAPPDATA\Local\Temp",
        "$env:APPDATA\Local\Temp",
        "$env:USERPROFILE\Downloads"
    )

    $pathIsSuspicious = $false
    foreach ($sp in $suspiciousPaths) {
        if ($sp -and $Path.StartsWith($sp, 'InvariantCultureIgnoreCase')) {
            $pathIsSuspicious = $true
            break
        }
    }

    if ($SignatureStatus -ne "Valid" -and $pathIsSuspicious) {
        $riskLevel = "high"
        $riskReasons += "NoSignature+AbnormalPath"
    } elseif ($SignatureStatus -ne "Valid") {
        $riskLevel = "medium"
        $riskReasons += "NoValidSignature"
    }

    if ($pathIsSuspicious) {
        $riskLevel = "high"
        $riskReasons += "RunFromTempDir"
    }

    return @{ Level = $riskLevel; Reasons = $riskReasons }
}

$processes = Get-Process | Where-Object { $_.Path } | ForEach-Object {
    $proc = $_
    $path = $proc.Path
    $versionInfo = $null
    $sigStatus = "Unknown"
    $companyName = ""
    $isSystemPath = $path -match '\\System32\\' -or $path -match '\\SysWOW64\\' -or $path -match '\\Windows\\'

    try {
        $versionInfo = (Get-Item $path -ErrorAction SilentlyContinue).VersionInfo
        $companyName = $versionInfo.CompanyName
    } catch {}

    try {
        $sig = Get-AuthenticodeSignature -FilePath $path -ErrorAction SilentlyContinue
        if ($sig) {
            $sigStatus = $sig.Status.ToString()
        }
    } catch {}

    $risk = Get-ProcessRiskLevel -Path $path -SignatureStatus $sigStatus -IsSystemPath $isSystemPath

    [PSCustomObject]@{
        name = $proc.Name
        pid = $proc.Id
        path = $path
        company = $companyName
        signatureStatus = $sigStatus
        riskLevel = $risk.Level
        riskReasons = $risk.Reasons
        isSystem = $isSystemPath
    }
} | Sort-Object Name, PID

$processData = @{
    timestamp = (Get-Date -Format "yyyy-MM-ddTHH:mm:ss")
    totalCount = $processes.Count
    systemCount = ($processes | Where-Object { $_.isSystem }).Count
    userCount = ($processes | Where-Object { -not $_.isSystem }).Count
    signedCount = ($processes | Where-Object { $_.signatureStatus -eq "Valid" }).Count
    unsignedCount = ($processes | Where-Object { $_.signatureStatus -ne "Valid" }).Count
    highRiskCount = ($processes | Where-Object { $_.riskLevel -eq "high" }).Count
    mediumRiskCount = ($processes | Where-Object { $_.riskLevel -eq "medium" }).Count
    processes = $processes
}

$jsonOutput = $processData | ConvertTo-Json -Depth 10

if (Test-Path $DataPath) {
    Copy-Item -Path $DataPath -Destination $LastReportPath -Force
}

$jsonOutput | Out-File -FilePath $DataPath -Encoding UTF8

Write-Output "Data collected: $DataPath"
Write-Output "Total: $($processData.totalCount) | System: $($processData.systemCount) | User: $($processData.userCount) | High Risk: $($processData.highRiskCount)"