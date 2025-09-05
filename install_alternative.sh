#!/bin/bash

# Alternative installation script for Telegram Music Bot
# This script installs packages one by one to identify issues

echo "🎵 Telegram Music Bot - Alternative Installation"
echo "=============================================="
echo

# Color codes for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Function to print colored output
print_info() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Check Python version
check_python() {
    print_info "Checking Python installation..."
    if command -v python3.8 &> /dev/null; then
        PYTHON_CMD="python3.8"
        print_info "Python 3.8 found"
    elif command -v python3.9 &> /dev/null; then
        PYTHON_CMD="python3.9"
        print_info "Python 3.9 found"
    elif command -v python3.10 &> /dev/null; then
        PYTHON_CMD="python3.10"
        print_info "Python 3.10 found"
    elif command -v python3.11 &> /dev/null; then
        PYTHON_CMD="python3.11"
        print_info "Python 3.11 found"
    elif command -v python3 &> /dev/null; then
        PYTHON_VERSION=$($PYTHON_CMD -c 'import sys; print(".".join(map(str, sys.version_info[:2])))')
        if [[ $(echo "$PYTHON_VERSION >= 3.8" | bc -l) -eq 1 ]]; then
            PYTHON_CMD="python3"
            print_info "Python $PYTHON_VERSION found"
        else
            print_error "Python 3.8 or higher is required. Found: $PYTHON_VERSION"
            exit 1
        fi
    else
        print_error "Python 3.8 or higher is not installed"
        exit 1
    fi
}

# Upgrade pip
upgrade_pip() {
    print_info "Upgrading pip..."
    $PYTHON_CMD -m pip install --upgrade pip
    if [ $? -eq 0 ]; then
        print_info "pip upgraded successfully"
    else
        print_error "Failed to upgrade pip"
        exit 1
    fi
}

# Install packages one by one
install_packages() {
    print_info "Installing packages one by one..."

    # List of packages to install
    packages=(
        "requests>=2.31.0"
        "beautifulsoup4>=4.12.0"
        "lxml>=4.9.0"
        "aiohttp>=3.9.0"
        "python-dotenv>=1.0.0"
        "Pillow>=10.0.0"
        "mutagen>=1.46.0"
        "psutil>=5.9.0"
        "yt-dlp>=2023.12.30"
        "spotipy>=2.23.0"
        "selenium>=4.15.0"
        "webdriver-manager>=4.0.1"
        "ffmpeg-python>=0.2.0"
        "uvloop>=0.19.0"
        "python-telegram-bot>=20.0"
        "shazamio>=0.8.1"
    )

    failed_packages=()

    for package in "${packages[@]}"; do
        print_info "Installing $package..."
        if $PYTHON_CMD -m pip install "$package"; then
            print_info "✅ $package installed successfully"
        else
            print_error "❌ Failed to install $package"
            failed_packages+=("$package")
        fi
    done

    # Report failed packages
    if [ ${#failed_packages[@]} -eq 0 ]; then
        print_info "🎉 All packages installed successfully!"
    else
        print_error "The following packages failed to install:"
        for package in "${failed_packages[@]}"; do
            echo "  - $package"
        done
        print_warning "You may need to install these packages manually"
    fi
}

# Test installation
test_installation() {
    print_info "Testing installation..."

    # Test critical packages
    test_packages=(
        "telegram"
        "shazamio"
        "yt_dlp"
        "spotipy"
        "requests"
        "aiohttp"
    )

    failed_tests=()

    for package in "${test_packages[@]}"; do
        if $PYTHON_CMD -c "import $package" 2>/dev/null; then
            print_info "✅ $package is working"
        else
            print_error "❌ $package is not working"
            failed_tests+=("$package")
        fi
    done

    if [ ${#failed_tests[@]} -eq 0 ]; then
        print_info "🎉 All critical packages are working!"
    else
        print_error "The following packages are not working:"
        for package in "${failed_tests[@]}"; do
            echo "  - $package"
        done
        return 1
    fi
}

# Create virtual environment option
create_venv() {
    echo
    read -p "Do you want to create a virtual environment? (y/n): " create_venv
    if [[ $create_venv =~ ^[Yy]$ ]]; then
        print_info "Creating virtual environment..."
        $PYTHON_CMD -m venv venv
        source venv/bin/activate
        print_info "Virtual environment created and activated"
        PYTHON_CMD="python"
    fi
}

# Main function
main() {
    echo "Starting alternative installation process..."
    echo

    # Check Python
    check_python

    # Create virtual environment (optional)
    create_venv

    # Upgrade pip
    upgrade_pip

    # Install packages
    install_packages

    # Test installation
    if test_installation; then
        echo
        echo "🎉 Installation completed successfully!"
        echo
        echo "Next steps:"
        echo "1. Run the setup script: ./setup.sh"
        echo "2. Or configure manually in config/config.py"
        echo "3. Run the bot: ./start_bot.sh"
    else
        echo
        print_error "Some packages are not working properly"
        echo "Please check the error messages above and try to fix the issues manually"
        exit 1
    fi
}

# Run main function
main "$@"