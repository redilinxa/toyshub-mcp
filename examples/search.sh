#!/usr/bin/env bash
# Quick smoke-test of the Toys Hub MCP endpoint. Demonstrates calling
# tools/list and then search_products via raw curl + JSON-RPC 2.0.
# Use this if you're integrating from a language that doesn't have an
# MCP SDK yet (Bash, Ruby, Java, etc.) — just speak HTTP.

set -e
ENDPOINT="${1:-https://toyshub.al/mcp}"

echo "1) Probing server identity (GET):"
curl -s "$ENDPOINT" | jq .

echo ""
echo "2) Listing tools (tools/list):"
curl -s -X POST "$ENDPOINT" \
  -H "Content-Type: application/json" \
  -d '{"jsonrpc":"2.0","id":1,"method":"tools/list","params":{}}' \
  | jq '.result.tools[] | {name, description}'

echo ""
echo "3) Searching for 'magnetic' toys (search_products):"
curl -s -X POST "$ENDPOINT" \
  -H "Content-Type: application/json" \
  -d '{
    "jsonrpc":"2.0",
    "id":2,
    "method":"tools/call",
    "params":{
      "name":"search_products",
      "arguments":{"query":"magnetic","limit":3,"lang":"en"}
    }
  }' \
  | jq -r '.result.content[0].text' \
  | jq '.products[] | {name, price, url}'
