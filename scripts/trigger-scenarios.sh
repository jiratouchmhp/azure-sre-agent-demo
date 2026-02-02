#!/bin/bash
#############################################
# Azure SRE Agent Demo - Scenario Triggers
#############################################

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m'

# Get API URL from Terraform output or environment variable
get_api_url() {
    if [ -n "$API_URL" ]; then
        echo "$API_URL"
        return
    fi

    SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
    cd "${SCRIPT_DIR}/../infrastructure" 2>/dev/null && terraform output -raw api_app_url 2>/dev/null || echo "http://localhost:5000"
}

API_BASE=$(get_api_url)

echo -e "${BLUE}========================================${NC}"
echo -e "${BLUE}  Azure SRE Agent Demo - Triggers      ${NC}"
echo -e "${BLUE}========================================${NC}"
echo -e "API Base URL: ${CYAN}${API_BASE}${NC}"
echo ""

show_menu() {
    echo -e "${YELLOW}Choose a scenario to trigger:${NC}"
    echo ""
    echo "  ${GREEN}1)${NC} CPU Spike (30 seconds, 85% intensity)"
    echo "  ${GREEN}2)${NC} Memory Leak (250MB allocation)"
    echo "  ${GREEN}3)${NC} Slow Database Query (10 second delay)"
    echo "  ${GREEN}4)${NC} Error Burst (50 errors)"
    echo "  ${GREEN}5)${NC} Chaos Mode (CPU + Memory + Errors)"
    echo ""
    echo "  ${CYAN}6)${NC} Clear Memory Leaks"
    echo "  ${CYAN}7)${NC} Check Health Status"
    echo "  ${CYAN}8)${NC} View Current Metrics"
    echo ""
    echo "  ${RED}0)${NC} Exit"
    echo ""
}

trigger_cpu() {
    echo -e "${YELLOW}Triggering CPU Spike...${NC}"
    echo "This will cause high CPU usage for 120 seconds"
    echo ""

    response=$(curl -s -X POST "${API_BASE}/api/heavy-compute?durationSeconds=120&intensity=85")

    echo -e "${GREEN}Response:${NC}"
    echo "$response" | jq . 2>/dev/null || echo "$response"
    echo ""
    echo -e "${CYAN}Watch Azure Monitor for CPU alerts!${NC}"
}

trigger_memory() {
    echo -e "${YELLOW}Triggering Memory Leak...${NC}"
    echo "This will allocate 1250MB of memory that won't be released"
    echo ""

    response=$(curl -s -X POST "${API_BASE}/api/memory-leak?allocationMb=250&iterations=5")

    echo -e "${GREEN}Response:${NC}"
    echo "$response" | jq . 2>/dev/null || echo "$response"
    echo ""
    echo -e "${CYAN}Watch Azure Monitor for memory alerts!${NC}"
}

trigger_slow_query() {
    echo -e "${YELLOW}Triggering Slow Database Query...${NC}"
    echo "This will execute a 10-second delayed PostgreSQL query"
    echo ""

    response=$(curl -s -X POST "${API_BASE}/api/slow-query?delaySeconds=10")

    echo -e "${GREEN}Response:${NC}"
    echo "$response" | jq . 2>/dev/null || echo "$response"
    echo ""
    echo -e "${CYAN}Watch Azure Monitor for database CPU alerts!${NC}"
}

trigger_errors() {
    echo -e "${YELLOW}Triggering Error Burst...${NC}"
    echo "This will generate 50 application errors"
    echo ""

    response=$(curl -s -X POST "${API_BASE}/api/error-burst?count=50&errorType=generic")

    echo -e "${GREEN}Response:${NC}"
    echo "$response" | jq . 2>/dev/null || echo "$response"
    echo ""
    echo -e "${CYAN}Watch Application Insights for error spike!${NC}"
}

trigger_chaos() {
    echo -e "${RED}Triggering CHAOS MODE...${NC}"
    echo "This will trigger CPU spike + Memory leak + Errors simultaneously"
    echo ""

    response=$(curl -s -X POST "${API_BASE}/api/chaos?cpu=true&memory=true&errors=true")

    echo -e "${GREEN}Response:${NC}"
    echo "$response" | jq . 2>/dev/null || echo "$response"
    echo ""
    echo -e "${CYAN}Watch Azure Monitor for multiple alerts!${NC}"
}

clear_memory() {
    echo -e "${CYAN}Clearing Memory Leaks...${NC}"

    response=$(curl -s -X DELETE "${API_BASE}/api/memory-leak")

    echo -e "${GREEN}Response:${NC}"
    echo "$response" | jq . 2>/dev/null || echo "$response"
}

check_health() {
    echo -e "${CYAN}Checking Health Status...${NC}"

    response=$(curl -s "${API_BASE}/api/health")
    status=$?

    if [ $status -eq 0 ]; then
        echo -e "${GREEN}API is healthy!${NC}"
        echo "$response" | jq . 2>/dev/null || echo "$response"
    else
        echo -e "${RED}API health check failed!${NC}"
    fi
}

view_metrics() {
    echo -e "${CYAN}Current Metrics...${NC}"

    response=$(curl -s "${API_BASE}/api/metrics")

    echo -e "${GREEN}Response:${NC}"
    echo "$response" | jq . 2>/dev/null || echo "$response"
}

# Main loop
while true; do
    show_menu
    read -p "Enter choice [0-8]: " choice
    echo ""

    case $choice in
        1) trigger_cpu ;;
        2) trigger_memory ;;
        3) trigger_slow_query ;;
        4) trigger_errors ;;
        5) trigger_chaos ;;
        6) clear_memory ;;
        7) check_health ;;
        8) view_metrics ;;
        0) echo "Goodbye!"; exit 0 ;;
        *) echo -e "${RED}Invalid choice${NC}" ;;
    esac

    echo ""
    read -p "Press Enter to continue..."
    echo ""
done
