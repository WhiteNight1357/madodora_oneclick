param(
    [string]$ConfigPath = (Join-Path $PSScriptRoot 'launch-game.json')
)

$ErrorActionPreference = 'Stop'

function Read-Config {
    param([string]$Path)
    if (-not (Test-Path -LiteralPath $Path)) {
        throw "설정 파일을 찾을 수 없습니다: $Path"
    }
    Get-Content -LiteralPath $Path -Raw | ConvertFrom-Json
}

function Test-ExpectedSteamAccount {
    param(
        [string]$LoginUsersPath,
        [string]$ExpectedSteamId
    )

    if (-not (Test-Path -LiteralPath $LoginUsersPath)) { return $false }
    $vdf = Get-Content -LiteralPath $LoginUsersPath -Raw
    # Steam은 계정별 마지막 사용 시각을 timestamp로 기록합니다.
    $accountPattern = '(?ms)^\s*"(?<id>\d{17})"\s*\{\s*(?<body>[^}]*)\}'
    $latestTimestamp = [long]::MinValue
    $latestSteamId = $null
    foreach ($account in [regex]::Matches($vdf, $accountPattern)) {
        $timestampMatch = [regex]::Match($account.Groups['body'].Value, '"timestamp"\s*"(?<value>\d+)"')
        if (-not $timestampMatch.Success) { continue }
        $timestamp = [long]$timestampMatch.Groups['value'].Value
        if ($timestamp -gt $latestTimestamp) {
            $latestTimestamp = $timestamp
            $latestSteamId = $account.Groups['id'].Value
        }
    }
    return $latestSteamId -eq $ExpectedSteamId
}

function Test-RememberedSteamAccount {
    param(
        [string]$LoginUsersPath,
        [string]$ExpectedSteamId
    )

    if (-not (Test-Path -LiteralPath $LoginUsersPath)) { return $false }
    $vdf = Get-Content -LiteralPath $LoginUsersPath -Raw
    $pattern = '(?s)"' + [regex]::Escape($ExpectedSteamId) + '"\s*\{[^}]*\}'
    return [regex]::IsMatch($vdf, $pattern)
}

function Start-ConfiguredProcess {
    param($ProcessConfig, [string]$Label)
    if (-not $ProcessConfig.Enabled) { return }
    $exe = [string]$ProcessConfig.Executable
    if (-not (Test-Path -LiteralPath $exe)) { throw "$Label 실행 파일을 찾을 수 없습니다: $exe" }
    $workingDirectory = [string]$ProcessConfig.WorkingDirectory
    if ([string]::IsNullOrWhiteSpace($workingDirectory)) {
        $workingDirectory = Split-Path -Parent $exe
    }
    if (-not (Test-Path -LiteralPath $workingDirectory -PathType Container)) {
        throw "$Label 작업 폴더를 찾을 수 없습니다: $workingDirectory"
    }
    $args = @()
    if ($ProcessConfig.Arguments) { $args = @($ProcessConfig.Arguments) }
    if ($args.Count -gt 0) {
        Start-Process -FilePath $exe -WorkingDirectory $workingDirectory -ArgumentList $args
    } else {
        Start-Process -FilePath $exe -WorkingDirectory $workingDirectory
    }
}

$config = Read-Config -Path $ConfigPath

if (-not (Get-Process -Name 'steam' -ErrorAction SilentlyContinue)) {
    if (-not (Test-Path -LiteralPath $config.Steam.Executable)) {
        throw "Steam 실행 파일을 찾을 수 없습니다: $($config.Steam.Executable)"
    }
    Start-Process -FilePath $config.Steam.Executable
}

# 원하는 계정이 가장 최근 사용 계정이 아니면 저장 계정인지 확인한 뒤 Steam UI에서 선택할 시간을 줍니다.
$loginUsersPath = [string]$config.Steam.LoginUsersPath
$expectedSteamId = [string]$config.Steam.ExpectedSteamId
if (-not (Test-ExpectedSteamAccount -LoginUsersPath $loginUsersPath -ExpectedSteamId $expectedSteamId)) {
    if (-not (Test-RememberedSteamAccount -LoginUsersPath $loginUsersPath -ExpectedSteamId $expectedSteamId)) {
        throw "Steam에 지정 계정($expectedSteamId)이 저장된 계정으로 없습니다. Steam에서 해당 계정에 로그인하고 다시 실행하세요."
    }

    Write-Host "지정 계정 $expectedSteamId 은(는) 저장돼 있지만 가장 최근 사용 계정으로 확인되지 않았습니다."
    Write-Host 'Steam UI에서 계정 전환을 열고 지정 계정을 선택하세요. 선택이 완료되면 자동으로 다음 단계로 진행합니다.'
    $accountDeadline = (Get-Date).AddSeconds([int]$config.Steam.AccountWaitSeconds)
    do {
        Start-Sleep -Seconds 2
        if (Test-ExpectedSteamAccount -LoginUsersPath $loginUsersPath -ExpectedSteamId $expectedSteamId) { break }
    } while ((Get-Date) -lt $accountDeadline)

    if (-not (Test-ExpectedSteamAccount -LoginUsersPath $loginUsersPath -ExpectedSteamId $expectedSteamId)) {
        throw 'Steam 계정 변경을 확인하지 못했습니다. 계정 변경을 마친 뒤 런처를 다시 실행하세요.'
    }
}

# VPN 클라이언트가 자동 연결하도록 실행합니다.
if ($config.Vpn.Enabled) {
    Start-ConfiguredProcess -ProcessConfig $config.Vpn -Label 'VPN'
}

# 오버레이 앱을 실행한 다음 Steam 게임을 시작합니다.
Start-ConfiguredProcess -ProcessConfig $config.Overlay -Label '오버레이'
Start-Sleep -Seconds ([int]$config.Overlay.StartupDelaySeconds)

$appId = [string]$config.Game.AppId
if ($appId -notmatch '^\d+$') { throw 'Game.AppId는 Steam 게임의 숫자 App ID여야 합니다.' }
Start-Process -FilePath "steam://run/$appId"

Write-Host "실행 요청 완료: Steam AppID $appId (계정 $($config.Steam.ExpectedSteamId))"
