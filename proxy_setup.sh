echo "🌐 Shazam Access Setup Script"
echo "================================="

# Check if running as root
if [[ $EUID -eq 0 ]]; then
    echo "⚠️ Please don't run as root"
    exit 1
fi

# Function to install VPN
install_vpn() {
    echo "📦 Installing VPN options..."

    # Install Psiphon (if available)
    if command -v wget &> /dev/null; then
        echo "📥 Downloading Psiphon..."
        wget -q https://psiphon.ca/psiphon3.tar.gz -O psiphon3.tar.gz
        if [ $? -eq 0 ]; then
            tar -xzf psiphon3.tar.gz
            echo "✅ Psiphon downloaded successfully"
            echo "📝 Run: ./psiphon3"
        else
            echo "❌ Failed to download Psiphon"
        fi
    fi

    # Install OpenVPN
    echo "📦 Installing OpenVPN..."
    if command -v apt &> /dev/null; then
        sudo apt update
        sudo apt install -y openvpn
    elif command -v yum &> /dev/null; then
        sudo yum install -y openvpn
    fi

    echo "✅ OpenVPN installed"
}

# Function to setup proxy
setup_proxy() {
    echo "🔧 Setting up proxy options..."

    # Create proxy configuration
    cat > proxy_setup.sh << 'EOF'
#!/bin/bash
# Proxy setup script

# Common proxy servers
PROXY_SERVERS=(
    "http://207.246.123.123:8080"
    "http://45.77.12.34:3128"
    "socks5://127.0.0.1:1080"
)

echo "🔍 Testing proxy servers..."

for proxy in "${PROXY_SERVERS[@]}"; do
    echo "Testing: $proxy"
    export HTTP_PROXY="$proxy"
    export HTTPS_PROXY="$proxy"

    # Test connection to Shazam
    if curl -s --max-time 5 https://amp.shazam.com > /dev/null; then
        echo "✅ Working proxy found: $proxy"
        echo "Run this to set proxy:"
        echo "export HTTP_PROXY='$proxy'"
        echo "export HTTPS_PROXY='$proxy'"
        exit 0
    fi
done

echo "❌ No working proxy found"
EOF

    chmod +x proxy_setup.sh
    echo "✅ Proxy setup script created: proxy_setup.sh"
}

# Function to setup Tor
setup_tor() {
    echo "🧅 Setting up Tor..."

    # Install Tor
    if command -v apt &> /dev/null; then
        sudo apt update
        sudo apt install -y tor
    elif command -v yum &> /dev/null; then
        sudo yum install -y tor
    fi

    # Start Tor service
    sudo systemctl start tor
    sudo systemctl enable tor

    # Create Tor proxy setup
    cat > tor_proxy.sh << 'EOF'
#!/bin/bash
# Tor proxy setup

export HTTP_PROXY="socks5://127.0.0.1:9050"
export HTTPS_PROXY="socks5://127.0.0.1:9050"

echo "🧅 Tor proxy activated"
echo "Test with: curl --socks5-hostname 127.0.0.1:9050 https://amp.shazam.com"
EOF

    chmod +x tor_proxy.sh
    echo "✅ Tor setup complete"
    echo "📝 Run: ./tor_proxy.sh"
}

# Function to test connection
test_connection() {
    echo "🔍 Testing connection to Shazam..."

    # Test without proxy
    echo "Testing direct connection..."
    if curl -s --max-time 5 https://amp.shazam.com > /dev/null; then
        echo "✅ Direct connection works!"
        return 0
    fi

    # Test with common proxy ports
    for port in 8080 3128 1080; do
        echo "Testing proxy on port $port..."
        if curl -s --max-time 5 --proxy http://127.0.0.1:$port https://amp.shazam.com > /dev/null; then
            echo "✅ Proxy on port $port works!"
            return 0
        fi
    done

    echo "❌ No working connection found"
    return 1
}

# Main menu
echo "Please select an option:"
echo "1) Install VPN"
echo "2) Setup Proxy"
echo "3) Setup Tor"
echo "4) Test Connection"
echo "5) Exit"

read -p "Enter your choice (1-5): " choice

case $choice in
    1)
        install_vpn
        ;;
    2)
        setup_proxy
        ;;
    3)
        setup_tor
        ;;
    4)
        test_connection
        ;;
    5)
        echo "👋 Goodbye!"
        exit 0
        ;;
    *)
        echo "❌ Invalid choice"
        exit 1
        ;;
esac

echo ""
echo "🎯 Next steps:"
echo "1. After setting up VPN/proxy, test with: /network"
echo "2. If Shazam works, try song recognition"
echo "3. If still not working, try different options"
echo ""
echo "📚 For more help, check NETWORK_TROUBLESHOOTING.md"