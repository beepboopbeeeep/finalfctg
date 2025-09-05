#!/bin/bash

# PythonAnywhere Bot Runner
# This script should be run in a PythonAnywhere task

# Activate virtual environment if it exists
if [ -d "virtualenv" ]; then
    source virtualenv/bin/activate
fi

# Change to project directory
cd /home/Toosiet/tgmusica

# Start the bot
python3 src/main.py
