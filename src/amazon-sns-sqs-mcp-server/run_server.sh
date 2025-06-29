#!/bin/bash

# Load environment variables from .env file
export $(cat .env | grep -v '^#' | xargs)

# Run the server
/app/.venv/bin/awslabs.amazon-sns-sqs-mcp-server "$@"