$ErrorActionPreference = "Stop"
$PreviousProgressPreference = $ProgressPreference
$ProgressPreference = "SilentlyContinue"

$RepoSlug = "claw16/codex-pet-beishoufushu"
$Ref = if ($env:BEISHOUFUSHU_REF) { $env:BEISHOUFUSHU_REF } else { "main" }
$BaseUrl = if ($env:BEISHOUFUSHU_BASE_URL) {
    $env:BEISHOUFUSHU_BASE_URL.TrimEnd("/")
} else {
    "https://raw.githubusercontent.com/$RepoSlug/$Ref"
}
$CodexRoot = if ($env:CODEX_HOME) { $env:CODEX_HOME } else { Join-Path $HOME ".codex" }
$PetsRoot = Join-Path $CodexRoot "pets"
$Target = Join-Path $PetsRoot "beishoufushu"
$Stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$Backup = Join-Path $PetsRoot "beishoufushu.backup-$Stamp"
$TempDir = Join-Path ([System.IO.Path]::GetTempPath()) ("beishoufushu-" + [guid]::NewGuid())
$BackedUp = $false

function Invoke-Download {
    param(
        [Parameter(Mandatory = $true)][string]$Uri,
        [Parameter(Mandatory = $true)][string]$OutFile
    )

    $LastError = $null
    for ($Attempt = 1; $Attempt -le 3; $Attempt++) {
        try {
            Invoke-WebRequest -UseBasicParsing -TimeoutSec 30 $Uri -OutFile $OutFile
            return
        } catch {
            $LastError = $_
            if ($Attempt -lt 3) { Start-Sleep -Seconds $Attempt }
        }
    }
    throw "Download failed after 3 attempts: $Uri. $($LastError.Exception.Message)"
}

try {
    $TempPet = Join-Path $TempDir "pet"
    New-Item -ItemType Directory -Force -Path $TempPet | Out-Null

    $JsonPath = Join-Path $TempPet "pet.json"
    $SheetPath = Join-Path $TempPet "spritesheet.webp"
    $ChecksumsPath = Join-Path $TempDir "checksums.txt"

    Invoke-Download "$BaseUrl/pet/pet.json" $JsonPath
    Invoke-Download "$BaseUrl/pet/spritesheet.webp" $SheetPath
    Invoke-Download "$BaseUrl/checksums.txt" $ChecksumsPath

    $Expected = @{}
    foreach ($Line in Get-Content $ChecksumsPath) {
        if ($Line -match '^([0-9a-fA-F]{64})\s+(.+)$') {
            $Expected[$Matches[2]] = $Matches[1].ToLowerInvariant()
        }
    }

    $ActualJson = (Get-FileHash -Algorithm SHA256 $JsonPath).Hash.ToLowerInvariant()
    $ActualSheet = (Get-FileHash -Algorithm SHA256 $SheetPath).Hash.ToLowerInvariant()
    if ($Expected["pet/pet.json"] -ne $ActualJson -or $Expected["pet/spritesheet.webp"] -ne $ActualSheet) {
        throw "Checksum verification failed; nothing was installed."
    }

    $Manifest = Get-Content -Raw $JsonPath | ConvertFrom-Json
    if ($Manifest.spriteVersionNumber -ne 2) {
        throw "Downloaded manifest is not a Codex v2 pet."
    }

    New-Item -ItemType Directory -Force -Path $PetsRoot | Out-Null
    if (Test-Path $Target) {
        if (Test-Path $Backup) { $Backup = "$Backup-$PID" }
        Move-Item $Target $Backup
        $BackedUp = $true
        Write-Host "Backed up existing pet to: $Backup"
    }

    try {
        New-Item -ItemType Directory -Force -Path $Target | Out-Null
        Copy-Item $JsonPath, $SheetPath -Destination $Target
    } catch {
        Remove-Item -Recurse -Force $Target -ErrorAction SilentlyContinue
        if ($BackedUp) { Move-Item $Backup $Target }
        throw "Installation failed; the previous pet was restored. $($_.Exception.Message)"
    }

    Write-Host ""
    Write-Host "Installed 背手负鼠 to: $Target"
    Write-Host "Fully quit Codex and reopen it to load the update."
} finally {
    Remove-Item -Recurse -Force $TempDir -ErrorAction SilentlyContinue
    $ProgressPreference = $PreviousProgressPreference
}
