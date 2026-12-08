# Optical Disc Checksum Calculator

A PowerShell script that automatically detects the size of an optical disc and calculates multiple cryptographic checksums by reading the entire disc directly from the optical drive.

The script supports common hashing algorithms, displays real-time progress, and automatically detects SHA-3 support from the installed .NET runtime.

## Features

- **Automatic disc size detection** – Retrieves the optical disc size using Windows volume information.
- **Simple user input** – Only requires the optical drive letter (e.g., `D`).
- **Direct disc reading** – Reads the optical disc directly through its physical drive interface.
- **Multiple checksum algorithms** – Calculates several hashes in a single pass.
- **SHA-3 detection** – Automatically includes SHA-3 algorithms when supported by the installed .NET runtime.
- **Real-time progress** – Displays a percentage-based progress indicator while reading the disc.
- **Memory efficient** – Processes the disc in 4 MB chunks instead of loading the entire disc into memory.
- **Automatic resource cleanup** – Disposes of file streams and cryptographic objects, including when an error occurs.

## Supported Hash Algorithms

The following algorithms are supported by default:

| Algorithm | Hash Length |
|---|---:|
| MD5 | 128 bits |
| SHA-1 | 160 bits |
| SHA-256 | 256 bits |
| SHA-384 | 384 bits |
| SHA-512 | 512 bits |

The following SHA-3 algorithms are additionally enabled when supported by the installed .NET runtime:

| Algorithm | Hash Length |
|---|---:|
| SHA3-256 | 256 bits |
| SHA3-384 | 384 bits |
| SHA3-512 | 512 bits |

All available hashes are calculated simultaneously during a single read operation.

## Requirements

- Microsoft Windows
- Windows PowerShell or PowerShell with compatible .NET cryptography support
- An optical drive (CD, DVD, or Blu-ray)
- A readable optical disc
- Permission to access the optical drive

**Note:** SHA-3 availability depends on the installed .NET runtime and its cryptographic implementation.

## Installation

1. Download `OpticalDisc-ChecksumCalculator.ps1`.
2. Save the script to a folder of your choice.
3. Insert the optical disc you want to analyze.
4. Open PowerShell.

If script execution is restricted, you can allow script execution for the current PowerShell process:

```powershell
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
```

This does not permanently change your system's execution policy.

## Usage

Run the script from PowerShell:

```powershell
.\OpticalDisc-ChecksumCalculator.ps1
```

You will be prompted to enter your optical drive letter.

Example:

```text
Enter your optical drive letter (e.g. D): D
```

The script will then:

1. Detect the optical disc.
2. Retrieve its total size.
3. Open the optical drive for reading.
4. Read the entire disc in 4 MB chunks.
5. Calculate all supported checksums simultaneously.
6. Display the results after completing the read operation.

## Example Output

```text
Detecting optical disc...

Drive: D:
Disc size: 4700372992 bytes
Disc size: 4.38 GB

Reading disc and calculating checksums...

========================================
         OPTICAL DISC CHECKSUMS
========================================

Drive: D:
Bytes read: 4700372992

MD5 :
[MD5 checksum]

SHA1 :
[SHA1 checksum]

SHA256 :
[SHA256 checksum]

SHA384 :
[SHA384 checksum]

SHA512 :
[SHA512 checksum]

Checksum calculation finished.
```

The example hashes above are placeholders. Actual values depend on the contents of the disc.

## How It Works

### 1. Drive Detection

The script requests a drive letter and validates the input to ensure it is a single valid letter from A to Z.

### 2. Disc Size Detection

Windows Management Instrumentation (WMI), accessed through `Get-CimInstance`, retrieves the volume information:

```powershell
Get-CimInstance Win32_LogicalDisk
```

The reported volume size determines how many bytes the script attempts to read.

### 3. Hash Algorithm Initialization

The script initializes the standard hash algorithms and checks whether SHA-3 implementations are available.

### 4. Disc Reading

The disc is read sequentially using a 4 MB buffer.

Each data block is passed to every initialized hash algorithm using `TransformBlock()`.

This allows all checksums to be calculated in one reading pass.

### 5. Finalization

After all expected bytes have been read, each algorithm is finalized using `TransformFinalBlock()`.

The resulting hash values are converted into hexadecimal strings.

### 6. Resource Cleanup

The `finally` block ensures that the optical drive stream and cryptographic objects are disposed of properly.

## Error Handling

The script stops execution if any of the following conditions occur:

- An invalid drive letter is entered.
- No readable optical disc is detected.
- The disc size cannot be determined.
- The optical drive cannot be opened.
- An unexpected end of the disc is encountered during reading.

Errors are handled using PowerShell's `$ErrorActionPreference = "Stop"` setting.

## Important Notes

- The script reads the entire reported volume, not just individual files.
- Hashes are calculated from the raw byte stream exposed by the Windows optical drive.
- Different disc formats and drive implementations may expose different readable byte ranges.
- The resulting checksums are useful for comparing disc images or verifying consistency when the same byte range is read under equivalent conditions.
- MD5 and SHA-1 are included for compatibility and identification purposes. For security-sensitive integrity verification, prefer SHA-256 or stronger algorithms.
- The script does not create an ISO image or modify the contents of the disc.

## Limitations

- Designed for Windows optical drives.
- Requires a readable and accessible disc.
- Does not automatically retry read errors.
- Does not perform sector-level error correction or forensic recovery.
- Disc protection mechanisms and unusual media formats may prevent complete reading.
- SHA-3 support is dependent on the available .NET cryptographic providers.

## Use Cases

- Optical media archival
- CD, DVD, and Blu-ray integrity checks
- Disc verification
- Comparing physical media against previously recorded checksums
- Digital preservation workflows
- Identifying changes or inconsistencies between disc copies 
**Platform:** Microsoft Windows  
**Language:** PowerShell  
**Purpose:** Calculate multiple cryptographic checksums of an optical disc in a single reading pass.
