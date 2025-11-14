#!/bin/bash

# Forgejo Personal Installer - Dependency Checker
# This script checks if all required dependencies are installed

set -e

# Color codes for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Minimum required versions
MIN_DOCKER_VERSION=21
MIN_COMPOSE_VERSION=2

echo "Checking dependencies for Forgejo Personal Installer..."
echo ""

# Track if all dependencies are met
ALL_DEPS_MET=true

# Function to compare versions
version_ge() {
    # Returns 0 (true) if $1 >= $2
    printf '%s\n%s\n' "$2" "$1" | sort -V -C
}

# Check Docker
echo -n "Checking Docker... "
if command -v docker &> /dev/null; then
    DOCKER_VERSION=$(docker --version | grep -oP '\d+\.\d+\.\d+' | head -1)
    DOCKER_MAJOR=$(echo "$DOCKER_VERSION" | cut -d. -f1)

    if [ "$DOCKER_MAJOR" -ge "$MIN_DOCKER_VERSION" ]; then
        echo -e "${GREEN}✓${NC} Found Docker v$DOCKER_VERSION"
    else
        echo -e "${RED}✗${NC} Docker v$DOCKER_VERSION found, but v$MIN_DOCKER_VERSION or higher is required"
        ALL_DEPS_MET=false
    fi
else
    echo -e "${RED}✗${NC} Not found (required: v$MIN_DOCKER_VERSION or higher)"
    ALL_DEPS_MET=false
fi

# Check Docker Compose
echo -n "Checking Docker Compose... "
if command -v docker-compose &> /dev/null; then
    COMPOSE_VERSION=$(docker-compose --version | grep -oP '\d+\.\d+\.\d+' | head -1)
    COMPOSE_MAJOR=$(echo "$COMPOSE_VERSION" | cut -d. -f1)

    if [ "$COMPOSE_MAJOR" -ge "$MIN_COMPOSE_VERSION" ]; then
        echo -e "${GREEN}✓${NC} Found Docker Compose v$COMPOSE_VERSION"
    else
        echo -e "${RED}✗${NC} Docker Compose v$COMPOSE_VERSION found, but v$MIN_COMPOSE_VERSION or higher is required"
        ALL_DEPS_MET=false
    fi
elif docker compose version &> /dev/null; then
    COMPOSE_VERSION=$(docker compose version | grep -oP '\d+\.\d+\.\d+' | head -1)
    COMPOSE_MAJOR=$(echo "$COMPOSE_VERSION" | cut -d. -f1)

    if [ "$COMPOSE_MAJOR" -ge "$MIN_COMPOSE_VERSION" ]; then
        echo -e "${GREEN}✓${NC} Found Docker Compose (plugin) v$COMPOSE_VERSION"
    else
        echo -e "${RED}✗${NC} Docker Compose v$COMPOSE_VERSION found, but v$MIN_COMPOSE_VERSION or higher is required"
        ALL_DEPS_MET=false
    fi
else
    echo -e "${RED}✗${NC} Not found (required: v$MIN_COMPOSE_VERSION or higher)"
    ALL_DEPS_MET=false
fi

# Check if Docker daemon is running
echo -n "Checking Docker daemon... "
if docker info &> /dev/null; then
    echo -e "${GREEN}✓${NC} Running"
else
    echo -e "${YELLOW}⚠${NC} Docker is installed but daemon is not running"
    ALL_DEPS_MET=false
fi

echo ""
echo "=========================================="

if [ "$ALL_DEPS_MET" = true ]; then
    echo -e "${GREEN}All dependencies are met!${NC}"
    echo "You can proceed with the installation."
    exit 0
else
    echo -e "${RED}Some dependencies are missing or outdated.${NC}"
    echo ""
    echo "Installation instructions:"
    echo "  Docker: https://docs.docker.com/get-docker/"
    echo "  Docker Compose: https://docs.docker.com/compose/install/"
    exit 1
fi
