#!/bin/bash

# Local testing script for STDIO to SSE mode switch
# Usage: ./test_local.sh

set -e

echo "=== Amazon SNS-SQS MCP Server Local Test ==="
echo ""

# Check if we're in the right directory
if [ ! -f "pyproject.toml" ]; then
    echo "Error: Please run this script from the amazon-sns-sqs-mcp-server directory"
    exit 1
fi

# Function to check if port is available
check_port() {
    local port=$1
    if lsof -Pi :$port -sTCP:LISTEN -t >/dev/null 2>&1; then
        echo "Port $port is already in use"
        return 1
    else
        echo "Port $port is available"
        return 0
    fi
}

# Install dependencies
echo "1. Installing dependencies..."
if [ ! -d ".venv" ]; then
    python3 -m venv .venv
fi

source .venv/bin/activate
pip install -e .

echo "✓ Dependencies installed"
echo ""

# Set up environment variables
export AWS_REGION=${AWS_REGION:-us-east-1}
export AWS_ACCESS_KEY_ID=${AWS_ACCESS_KEY_ID:-test-key-id}
export AWS_SECRET_ACCESS_KEY=${AWS_SECRET_ACCESS_KEY:-test-secret-key}

echo "2. Environment variables set:"
echo "   AWS_REGION: $AWS_REGION"
echo "   AWS_ACCESS_KEY_ID: $AWS_ACCESS_KEY_ID"
echo "   AWS_SECRET_ACCESS_KEY: [HIDDEN]"
echo ""

# Test STDIO mode first
echo "3. Testing STDIO mode..."
echo "   (This will run for 3 seconds then exit)"
timeout 3s python -m awslabs.amazon_sns_sqs_mcp_server.server --allow-resource-creation || echo "   ✓ STDIO mode test completed"
echo ""

# Check if port 8000 is available
echo "4. Checking port availability..."
if ! check_port 8000; then
    echo "   Please kill the process using port 8000 or use a different port"
    echo "   You can find the process with: lsof -i :8000"
    exit 1
fi
echo ""

echo "=== Ready for SSE mode testing ==="
echo ""
echo "Next steps:"
echo "1. Run: source .venv/bin/activate"
echo "2. Start SSE server: python -m awslabs.amazon_sns_sqs_mcp_server.server --transport sse --allow-resource-creation"
echo "3. Test HTTP endpoint: curl http://localhost:8000/health"
echo "4. Update Claude Desktop config with SSE settings"
echo ""