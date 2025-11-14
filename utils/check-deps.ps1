# Forgejo Personal Installer - Dependency Checker
# This script checks if all required dependencies are installed

# Minimum required versions
$MIN_DOCKER_VERSION = 21
$MIN_COMPOSE_VERSION = 2

Write-Host "Checking dependencies for Forgejo Personal Installer..." -ForegroundColor Cyan
Write-Host ""

# Track if all dependencies are met
$allDepsMet = $true

# Function to extract version number
function Get-VersionNumber {
    param([string]$versionString)

    if ($versionString -match '(\d+)\.(\d+)\.(\d+)') {
        return @{
            Major = [int]$matches[1]
            Minor = [int]$matches[2]
            Patch = [int]$matches[3]
            Full = "$($matches[1]).$($matches[2]).$($matches[3])"
        }
    }
    return $null
}

# Check Docker
Write-Host "Checking Docker... " -NoNewline
try {
    $dockerVersion = docker --version 2>$null
    if ($LASTEXITCODE -eq 0) {
        $version = Get-VersionNumber $dockerVersion
        if ($version -and $version.Major -ge $MIN_DOCKER_VERSION) {
            Write-Host "✓ Found Docker v$($version.Full)" -ForegroundColor Green
        } elseif ($version) {
            Write-Host "✗ Docker v$($version.Full) found, but v$MIN_DOCKER_VERSION or higher is required" -ForegroundColor Red
            $allDepsMet = $false
        } else {
            Write-Host "✗ Could not determine Docker version" -ForegroundColor Red
            $allDepsMet = $false
        }
    } else {
        throw
    }
} catch {
    Write-Host "✗ Not found (required: v$MIN_DOCKER_VERSION or higher)" -ForegroundColor Red
    $allDepsMet = $false
}

# Check Docker Compose
Write-Host "Checking Docker Compose... " -NoNewline
$composeFound = $false

# Try docker-compose command first
try {
    $composeVersion = docker-compose --version 2>$null
    if ($LASTEXITCODE -eq 0) {
        $composeFound = $true
        $version = Get-VersionNumber $composeVersion
        if ($version -and $version.Major -ge $MIN_COMPOSE_VERSION) {
            Write-Host "✓ Found Docker Compose v$($version.Full)" -ForegroundColor Green
        } elseif ($version) {
            Write-Host "✗ Docker Compose v$($version.Full) found, but v$MIN_COMPOSE_VERSION or higher is required" -ForegroundColor Red
            $allDepsMet = $false
        } else {
            Write-Host "✗ Could not determine Docker Compose version" -ForegroundColor Red
            $allDepsMet = $false
        }
    }
} catch {
    # Try docker compose plugin
    try {
        $composeVersion = docker compose version 2>$null
        if ($LASTEXITCODE -eq 0) {
            $composeFound = $true
            $version = Get-VersionNumber $composeVersion
            if ($version -and $version.Major -ge $MIN_COMPOSE_VERSION) {
                Write-Host "✓ Found Docker Compose (plugin) v$($version.Full)" -ForegroundColor Green
            } elseif ($version) {
                Write-Host "✗ Docker Compose v$($version.Full) found, but v$MIN_COMPOSE_VERSION or higher is required" -ForegroundColor Red
                $allDepsMet = $false
            } else {
                Write-Host "✗ Could not determine Docker Compose version" -ForegroundColor Red
                $allDepsMet = $false
            }
        }
    } catch {
        # Neither found
    }
}

if (-not $composeFound) {
    Write-Host "✗ Not found (required: v$MIN_COMPOSE_VERSION or higher)" -ForegroundColor Red
    $allDepsMet = $false
}

# Check if Docker daemon is running
Write-Host "Checking Docker daemon... " -NoNewline
try {
    docker info 2>&1 | Out-Null
    if ($LASTEXITCODE -eq 0) {
        Write-Host "✓ Running" -ForegroundColor Green
    } else {
        throw
    }
} catch {
    Write-Host "⚠ Docker is installed but daemon is not running" -ForegroundColor Yellow
    $allDepsMet = $false
}

Write-Host ""
Write-Host "==========================================" -ForegroundColor Cyan

if ($allDepsMet) {
    Write-Host "All dependencies are met!" -ForegroundColor Green
    Write-Host "You can proceed with the installation."
    exit 0
} else {
    Write-Host "Some dependencies are missing or outdated." -ForegroundColor Red
    Write-Host ""
    Write-Host "Installation instructions:"
    Write-Host "  Docker: https://docs.docker.com/get-docker/"
    Write-Host "  Docker Compose: https://docs.docker.com/compose/install/"
    exit 1
}
