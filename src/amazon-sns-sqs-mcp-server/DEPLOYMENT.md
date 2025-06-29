# Amazon SNS-SQS MCP Server Deployment Guide

## Local Development (STDIO)

### 1. Setup Claude Desktop Configuration

Copy the configuration to your Claude Desktop config file (`~/Library/Application Support/Claude/claude_desktop_config.json` on macOS):

```json
{
  "mcpServers": {
    "amazon-sns-sqs": {
      "command": "python",
      "args": [
        "-m", 
        "awslabs.amazon_sns_sqs_mcp_server.server",
        "--allow-resource-creation"
      ],
      "cwd": "/path/to/amazon-sns-sqs-mcp-server",
      "env": {
        "AWS_REGION": "us-east-1",
        "AWS_ACCESS_KEY_ID": "your-access-key-id",
        "AWS_SECRET_ACCESS_KEY": "your-secret-access-key"
      }
    }
  }
}
```

### 2. Install Dependencies

```bash
cd src/amazon-sns-sqs-mcp-server
pip install -e .
```

### 3. Test Local Connection

```bash
python -m awslabs.amazon_sns_sqs_mcp_server.server --allow-resource-creation
```

## Production Deployment (HTTP/SSE)

### Option 1: Docker Container

#### Build & Run Locally

```bash
# Build the image
docker build -t amazon-sns-sqs-mcp-server .

# Run in HTTP/SSE mode
docker run -p 8000:8000 \
  -e AWS_REGION=us-east-1 \
  -e AWS_ACCESS_KEY_ID=your-key \
  -e AWS_SECRET_ACCESS_KEY=your-secret \
  amazon-sns-sqs-mcp-server \
  awslabs.amazon-sns-sqs-mcp-server --transport sse --allow-resource-creation
```

#### Docker Compose

```bash
# Set environment variables
export AWS_ACCESS_KEY_ID=your-key
export AWS_SECRET_ACCESS_KEY=your-secret

# Run with docker-compose
docker-compose up -d
```

### Option 2: Cloudflare Deployment

#### Prerequisites

1. Install Wrangler CLI:
```bash
npm install -g wrangler
```

2. Login to Cloudflare:
```bash
wrangler login
```

3. Set secrets:
```bash
# Set AWS credentials as secrets
wrangler secret put AWS_ACCESS_KEY_ID
wrangler secret put AWS_SECRET_ACCESS_KEY
```

#### Deploy

```bash
# Deploy to production
wrangler deploy --env production

# Deploy to staging
wrangler deploy --env staging
```

#### GitHub Actions Deployment

1. Set repository secrets:
   - `CLOUDFLARE_API_TOKEN`
   - `CLOUDFLARE_ACCOUNT_ID`
   - `AWS_ACCESS_KEY_ID`
   - `AWS_SECRET_ACCESS_KEY`

2. Push to main branch to trigger deployment

### Option 3: Manual Server Deployment

```bash
# Install dependencies
pip install -e .

# Run in production mode
python -m awslabs.amazon_sns_sqs_mcp_server.server \
  --transport sse \
  --host 0.0.0.0 \
  --port 8000 \
  --allow-resource-creation
```

## Connecting Claude Desktop to Production Server

Update your Claude Desktop config to use HTTP/SSE transport:

```json
{
  "mcpServers": {
    "amazon-sns-sqs-prod": {
      "url": "https://your-domain.com/sse",
      "apiKey": "optional-api-key"
    }
  }
}
```

## Environment Variables

| Variable | Required | Default | Description |
|----------|----------|---------|-------------|
| `AWS_REGION` | Yes | - | AWS region |
| `AWS_ACCESS_KEY_ID` | Yes | - | AWS access key |
| `AWS_SECRET_ACCESS_KEY` | Yes | - | AWS secret key |
| `PORT` | No | 8000 | Server port |
| `ENVIRONMENT` | No | - | Environment name |

## Health Checks

- **HTTP/SSE mode**: `GET /health`
- **STDIO mode**: Process alive check via lsof

## Security Considerations

1. Use IAM roles instead of access keys when possible
2. Limit AWS permissions to minimum required
3. Use HTTPS in production
4. Implement API key authentication for public endpoints
5. Monitor and log all AWS API calls

## Troubleshooting

### Common Issues

1. **Connection timeout**: Check firewall and port accessibility
2. **AWS permission denied**: Verify IAM permissions
3. **Health check failing**: Check server logs and AWS connectivity

### Logs

```bash
# Docker logs
docker logs amazon-sns-sqs-mcp-server

# Direct execution logs are written to stdout/stderr
```

## Monitoring

The server provides:
- Health endpoint for load balancer checks
- AWS CloudWatch integration via boto3
- Standard HTTP status codes
- Structured logging output