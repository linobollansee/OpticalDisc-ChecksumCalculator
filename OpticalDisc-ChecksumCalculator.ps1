
# ============================================================
# Optical Disc Checksum Calculator
# Automatically detects disc size and calculates all hashes
# ============================================================

$ErrorActionPreference = "Stop"

# Ask only for the optical drive letter
$driveInput = (Read-Host "Enter your optical drive letter (e.g. D)").Trim().TrimEnd(':').ToUpper()

if ($driveInput -notmatch '^[A-Z]$') {
    throw "Invalid drive letter."
}

$drive = "\\.\$($driveInput):"

# Detect disc size using Windows volume information
Write-Host "`nDetecting optical disc..." -ForegroundColor Cyan

$volume = Get-CimInstance Win32_LogicalDisk -Filter "DeviceID='$($driveInput):'"

if (-not $volume -or -not $volume.Size) {
    throw "Unable to detect disc size. Is a readable disc inserted?"
}

$discBytes = [int64]$volume.Size

Write-Host "Drive: $driveInput`:" -ForegroundColor Green
Write-Host "Disc size: $discBytes bytes" -ForegroundColor Green
Write-Host ("Disc size: {0:N2} GB" -f ($discBytes / 1GB)) -ForegroundColor Green

# Discover all available .NET hash algorithms
$hashNames = @(
    "MD5",
    "SHA1",
    "SHA256",
    "SHA384",
    "SHA512"
)

# Add SHA-3 if supported by the installed .NET runtime
foreach ($name in @("SHA3_256", "SHA3_384", "SHA3_512")) {
    if ([System.Security.Cryptography.HashAlgorithm]::Create($name)) {
        $hashNames += $name
    }
}

$hashers = @{}

foreach ($name in $hashNames) {
    $hashers[$name] = [System.Security.Cryptography.HashAlgorithm]::Create($name)
}

$buffer = New-Object byte[] (4MB)
$remaining = $discBytes
$totalRead = [int64]0

$stream = $null

try {
    Write-Host "`nReading disc and calculating checksums..." -ForegroundColor Cyan

    $stream = [System.IO.File]::OpenRead($drive)

    while ($remaining -gt 0) {

        $toRead = [int][Math]::Min([int64]$buffer.Length, $remaining)

        $read = $stream.Read($buffer, 0, $toRead)

        if ($read -le 0) {
            throw "Unexpected end of disc. Expected $remaining additional bytes."
        }

        foreach ($hasher in $hashers.Values) {
            $hasher.TransformBlock(
                $buffer, 0, $read, $buffer, 0
            ) | Out-Null
        }

        $remaining -= $read
        $totalRead += $read

        $percent = [int](100 * $totalRead / $discBytes)

        Write-Progress `
            -Activity "Calculating disc checksums" `
            -Status "$percent% complete" `
            -PercentComplete $percent
    }

    # Finalize all hash calculations
    foreach ($hasher in $hashers.Values) {
        $hasher.TransformFinalBlock(
            [byte[]]::new(0), 0, 0
        ) | Out-Null
    }

    Write-Progress -Activity "Calculating disc checksums" -Completed

    # Display results
    Write-Host "`n========================================" -ForegroundColor Cyan
    Write-Host "         OPTICAL DISC CHECKSUMS         " -ForegroundColor Cyan
    Write-Host "========================================" -ForegroundColor Cyan

    Write-Host "Drive: $driveInput`:"
    Write-Host "Bytes read: $totalRead"
    Write-Host ""

    foreach ($name in $hashNames) {
        $hash = [BitConverter]::ToString(
            $hashers[$name].Hash
        ).Replace("-", "")

        Write-Host "$($name.Replace('_','-')) :" -ForegroundColor Green
        Write-Host $hash
        Write-Host ""
    }
}
finally {
    if ($stream) {
        $stream.Dispose()
    }

    foreach ($hasher in $hashers.Values) {
        if ($hasher) {
            $hasher.Dispose()
        }
    }

    Write-Progress -Activity "Calculating disc checksums" -Completed
}

Write-Host "Checksum calculation finished." -ForegroundColor Cyan
