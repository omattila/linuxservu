# Week 5 – CI/CD and Local AI Chat

## Overview
A locally hosted AI chat application built with Flask, MariaDB and Ollama.

## Architecture
- Frontend: HTML and JavaScript
- Backend: Python Flask
- AI model: Gemma 3 1B using Ollama
- Database: MariaDB
- Application server: Gunicorn
- Reverse proxy: Nginx
- CI/CD: GitHub Actions

## Features
- Local AI chat
- Conversation history stored in MariaDB
- Health endpoint at /viikko5/health
- Automated Python tests with pytest

## CI pipeline
GitHub Actions installs dependencies and runs pytest on pushes and pull requests to main.

## CD pipeline
After successful tests on a push to main, GitHub Actions connects to the server using SSH and executes deploy/deploy.sh.

The deployment script updates the application, installs dependencies and restarts Gunicorn.

## Security
Database credentials are stored in a server-side .env file.
The .env file and SSH private keys are excluded from Git.
GitHub SSH credentials are stored as repository secrets.

## Testing
Two automated tests passed locally:
- Homepage test
- Health endpoint test

The initial GitHub Actions CI run completed successfully.
