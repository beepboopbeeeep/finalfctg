import sys
import os

# Add the project directory to the Python path
project_home = '/home/Toosiet/tgmusica'
if project_home not in sys.path:
    sys.path = [project_home] + sys.path

# Change to the project directory
os.chdir(project_home)

# Import the bot application
from src.main import main

# This is the entry point for the PythonAnywhere web app
def application(environ, start_response):
    # For a bot, we don't need a WSGI application
    # We'll run the bot in a separate task
    return main()
