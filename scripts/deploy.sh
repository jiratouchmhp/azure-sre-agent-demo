#!/bin/bash
set -e

#############################################
# Azure SRE Agent Demo - Deployment Script
#############################################

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Script directory
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"

echo -e "${BLUE}========================================${NC}"
echo -e "${BLUE}  Azure SRE Agent Demo - Deployment    ${NC}"
echo -e "${BLUE}========================================${NC}"
echo ""

# Check prerequisites
check_prerequisites() {
    echo -e "${YELLOW}Checking prerequisites...${NC}"

    # Check Azure CLI
    if ! command -v az &> /dev/null; then
        echo -e "${RED}Error: Azure CLI is not installed${NC}"
        echo "Install from: https://docs.microsoft.com/en-us/cli/azure/install-azure-cli"
        exit 1
    fi

    # Check Terraform
    if ! command -v terraform &> /dev/null; then
        echo -e "${RED}Error: Terraform is not installed${NC}"
        echo "Install from: https://www.terraform.io/downloads.html"
        exit 1
    fi

    # Check .NET SDK
    if ! command -v dotnet &> /dev/null; then
        echo -e "${RED}Error: .NET SDK is not installed${NC}"
        echo "Install from: https://dotnet.microsoft.com/download"
        exit 1
    fi

    # Check Node.js
    if ! command -v node &> /dev/null; then
        echo -e "${RED}Error: Node.js is not installed${NC}"
        echo "Install from: https://nodejs.org/"
        exit 1
    fi

    echo -e "${GREEN}All prerequisites met!${NC}"
    echo ""
}

# Login to Azure
azure_login() {
    echo -e "${YELLOW}Checking Azure login status...${NC}"

    if ! az account show &> /dev/null; then
        echo "Please login to Azure..."
        az login
    fi

    # Show current subscription
    SUBSCRIPTION=$(az account show --query name -o tsv)
    echo -e "${GREEN}Using subscription: ${SUBSCRIPTION}${NC}"
    echo ""

    # Confirm subscription
    read -p "Is this the correct subscription? (y/n) " -n 1 -r
    echo ""
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        echo "Please set the correct subscription with: az account set --subscription <name-or-id>"
        exit 1
    fi
}

# Create terraform.tfvars
create_tfvars() {
    echo -e "${YELLOW}Creating terraform.tfvars...${NC}"

    TFVARS_FILE="${PROJECT_ROOT}/infrastructure/terraform.tfvars"

    if [ -f "$TFVARS_FILE" ]; then
        echo -e "${YELLOW}terraform.tfvars already exists. Skipping...${NC}"
        return
    fi

    # Generate random password for SQL
    SQL_PASSWORD=$(openssl rand -base64 16 | tr -dc 'a-zA-Z0-9!@#$%' | head -c 16)

    # Get user email for alerts
    read -p "Enter email address for alerts (or press Enter to skip): " ALERT_EMAIL

    cat > "$TFVARS_FILE" << EOF
# Auto-generated terraform.tfvars
# Generated on: $(date)

project_name = "sre-demo"
location     = "eastus2"
environment  = "demo"

sql_admin_username = "sqladmin"
sql_admin_password = "${SQL_PASSWORD}!"

alert_email = "${ALERT_EMAIL}"

# Demo options
create_security_gaps       = true
create_oversized_resources = true

tags = {
  environment = "demo"
  purpose     = "sre-agent-showcase"
  managed_by  = "terraform"
  owner       = "sre-team"
}
EOF

    echo -e "${GREEN}Created terraform.tfvars${NC}"
    echo -e "${YELLOW}NOTE: SQL password saved in terraform.tfvars - keep this secure!${NC}"
}

# Deploy infrastructure
deploy_infrastructure() {
    echo -e "${YELLOW}Deploying infrastructure with Terraform...${NC}"

    cd "${PROJECT_ROOT}/infrastructure"

    # Initialize Terraform
    echo "Running terraform init..."
    terraform init

    # Plan
    echo "Running terraform plan..."
    terraform plan -out=tfplan

    # Confirm deployment
    echo ""
    read -p "Do you want to apply this plan? (y/n) " -n 1 -r
    echo ""
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        echo "Deployment cancelled."
        exit 0
    fi

    # Apply
    echo "Running terraform apply..."
    terraform apply tfplan

    # Save outputs
    terraform output -json > outputs.json

    echo -e "${GREEN}Infrastructure deployed successfully!${NC}"
    cd -
}

# Build and deploy backend API
deploy_backend() {
    echo -e "${YELLOW}Building and deploying backend API...${NC}"

    cd "${PROJECT_ROOT}/app/backend"

    # Get App Service name from Terraform output
    API_APP_NAME=$(cd "${PROJECT_ROOT}/infrastructure" && terraform output -raw api_app_name 2>/dev/null || echo "")

    if [ -z "$API_APP_NAME" ]; then
        echo -e "${RED}Error: Could not get API app name from Terraform output${NC}"
        exit 1
    fi

    # Build
    echo "Building .NET application..."
    dotnet publish -c Release -o ./publish

    # Create zip for deployment
    echo "Creating deployment package..."
    cd publish
    zip -r ../deploy.zip .
    cd ..

    # Deploy to App Service
    echo "Deploying to App Service: ${API_APP_NAME}..."
    az webapp deployment source config-zip \
        --resource-group rg-sre-demo \
        --name "$API_APP_NAME" \
        --src deploy.zip

    # Cleanup
    rm -rf publish deploy.zip

    echo -e "${GREEN}Backend API deployed!${NC}"
    cd -
}

# Build and deploy frontend
deploy_frontend() {
    echo -e "${YELLOW}Building and deploying frontend...${NC}"

    cd "${PROJECT_ROOT}/app/frontend"

    # Get App Service name and API URL from Terraform output
    FRONTEND_APP_NAME=$(cd "${PROJECT_ROOT}/infrastructure" && terraform output -raw frontend_app_name 2>/dev/null || echo "")
    API_URL=$(cd "${PROJECT_ROOT}/infrastructure" && terraform output -raw api_app_url 2>/dev/null || echo "")

    if [ -z "$FRONTEND_APP_NAME" ]; then
        echo -e "${RED}Error: Could not get frontend app name from Terraform output${NC}"
        exit 1
    fi

    # Install dependencies
    echo "Installing npm dependencies..."
    npm install

    # Create env file for build
    echo "VITE_API_BASE_URL=${API_URL}" > .env.production

    # Build
    echo "Building React application..."
    npm run build

    # Create zip for deployment
    echo "Creating deployment package..."
    cd dist
    zip -r ../deploy.zip .
    cd ..

    # Deploy to App Service
    echo "Deploying to App Service: ${FRONTEND_APP_NAME}..."
    az webapp deployment source config-zip \
        --resource-group rg-sre-demo \
        --name "$FRONTEND_APP_NAME" \
        --src deploy.zip

    # Cleanup
    rm -rf deploy.zip .env.production

    echo -e "${GREEN}Frontend deployed!${NC}"
    cd -
}

# Print deployment summary
print_summary() {
    echo ""
    echo -e "${BLUE}========================================${NC}"
    echo -e "${BLUE}       Deployment Complete!            ${NC}"
    echo -e "${BLUE}========================================${NC}"
    echo ""

    cd "${PROJECT_ROOT}/infrastructure"

    FRONTEND_URL=$(terraform output -raw frontend_app_url 2>/dev/null || echo "N/A")
    API_URL=$(terraform output -raw api_app_url 2>/dev/null || echo "N/A")

    echo -e "${GREEN}Frontend URL:${NC} ${FRONTEND_URL}"
    echo -e "${GREEN}API URL:${NC} ${API_URL}"
    echo -e "${GREEN}API Health:${NC} ${API_URL}/api/health"
    echo -e "${GREEN}API Swagger:${NC} ${API_URL}/"
    echo ""
    echo -e "${YELLOW}Next Steps:${NC}"
    echo "1. Open the Frontend URL in your browser"
    echo "2. Configure Azure SRE Agent in the Azure Portal:"
    echo "   - Create a new SRE Agent"
    echo "   - Grant Reader access to rg-sre-demo resource group"
    echo "   - Upload sre-agent/org-standards.md"
    echo "   - Configure scheduled tasks from sre-agent/scheduled-tasks.json"
    echo "   - Configure incident response plans from sre-agent/incident-plans.json"
    echo ""
    echo "3. Use the demo trigger endpoints to simulate incidents"
    echo ""

    cd -
}

# Main deployment flow
main() {
    check_prerequisites
    azure_login
    create_tfvars
    deploy_infrastructure
    deploy_backend
    deploy_frontend
    print_summary
}

# Run main function
main "$@"
