# Copyright Amazon.com, Inc. or its affiliates. All Rights Reserved.
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#     http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.

"""Main server module for Amazon SNS and SQS MCP server."""

import argparse
import asyncio
import os
from awslabs.amazon_sns_sqs_mcp_server.consts import MCP_SERVER_VERSION
from awslabs.amazon_sns_sqs_mcp_server.sns import register_sns_tools
from awslabs.amazon_sns_sqs_mcp_server.sqs import register_sqs_tools
from mcp.server.fastmcp import FastMCP


# instantiate base server
mcp = FastMCP(
    'awslabs.amazon-sns-sqs-mcp-server',
    instructions="""Manage Amazon SNS topics, subscriptions, and Amazon SQS queues for messaging.""",
    dependencies=['pydantic', 'boto3'],
    version=MCP_SERVER_VERSION,
)


def main():
    """Run the MCP server with CLI argument support."""
    parser = argparse.ArgumentParser(
        description='An AWS Model Context Protocol (MCP) server for Amazon SNS and SQS'
    )

    parser.add_argument(
        '--allow-resource-creation',
        action='store_true',
        help='Allow tools that create resources on user AWS account',
    )
    
    parser.add_argument(
        '--transport',
        choices=['stdio', 'sse'],
        default='stdio',
        help='Transport method: stdio for local development, sse for HTTP/SSE production'
    )
    
    parser.add_argument(
        '--host',
        default='0.0.0.0',
        help='Host to bind to (default: 0.0.0.0)'
    )
    
    parser.add_argument(
        '--port',
        type=int,
        default=int(os.getenv('PORT', '8000')),
        help='Port to bind to (default: 8000, or PORT env var)'
    )

    args = parser.parse_args()

    disallow_resource_creation = False if args.allow_resource_creation else True

    register_sns_tools(mcp, disallow_resource_creation)
    register_sqs_tools(mcp, disallow_resource_creation)

    if args.transport == 'sse':
        mcp.run_sse(host=args.host, port=args.port)
    else:
        mcp.run()


if __name__ == '__main__':
    main()
