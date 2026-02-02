#!/bin/bash
#############################################
# Azure SRE Agent Demo - Cleanup Script
#############################################

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"

echo -e "${RED}========================================${NC}"
echo -e "${RED}     Azure SRE Agent Demo - Cleanup    ${NC}"
echo -e "${RED}========================================${NC}"
echo ""
echo -e "${YELLOW}WARNING: This will destroy all demo resources!${NC}"
echo ""
read -p "Are you sure you want to continue? (yes/no) " -r
echo ""

if [[ ! $REPLY == "yes" ]]; then
    echo "Cleanup cancelled."
    exit 0
fi

echo -e "${YELLOW}Destroying Terraform resources...${NC}"
cd "${PROJECT_ROOT}/infrastructure"

terraform destroy -auto-approve

echo ""
echo -e "${GREEN}Cleanup complete!${NC}"
echo ""
echo "Note: The following may need manual cleanup:"
echo "  - SRE Agent configuration in Azure Portal"
echo "  - Any Azure DevOps/GitHub issues created"
echo "  - Teams channel integrations"
