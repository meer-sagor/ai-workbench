#!/usr/bin/env bash
echo "🛑 Stopping AI Workbench..."
docker compose down
echo "✅ All services stopped."
echo ""
echo "To also remove model data: docker compose down -v"
