#!/bin/bash
# Tor proxy setup

export HTTP_PROXY="socks5://127.0.0.1:9050"
export HTTPS_PROXY="socks5://127.0.0.1:9050"

echo "🧅 Tor proxy activated"
echo "Test with: curl --socks5-hostname 127.0.0.1:9050 https://amp.shazam.com"
