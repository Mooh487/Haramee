#!/bin/bash

# Haramee Deployment Script
# This script helps deploy the Haramee contracts to different networks

set -e  # Exit on any error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Function to print colored output
print_status() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Function to check if required tools are installed
check_dependencies() {
    print_status "Checking dependencies..."
    
    if ! command -v clarinet &> /dev/null; then
        print_error "Clarinet is not installed. Please install it first."
        exit 1
    fi
    
    if ! command -v npm &> /dev/null; then
        print_error "npm is not installed. Please install Node.js and npm first."
        exit 1
    fi
    
    print_success "All dependencies are installed"
}

# Function to run contract checks
run_checks() {
    print_status "Running contract checks..."
    
    if ! clarinet check; then
        print_error "Contract checks failed. Please fix the issues before deploying."
        exit 1
    fi
    
    print_success "Contract checks passed"
}

# Function to run tests
run_tests() {
    print_status "Running tests..."
    
    if ! npm test; then
        print_error "Tests failed. Please fix the issues before deploying."
        exit 1
    fi
    
    print_success "All tests passed"
}

# Function to deploy to devnet
deploy_devnet() {
    print_status "Deploying to devnet..."
    
    # Check if devnet is running
    if ! curl -s http://localhost:20443/v2/info > /dev/null; then
        print_warning "Devnet is not running. Starting devnet..."
        clarinet devnet start &
        DEVNET_PID=$!
        
        # Wait for devnet to be ready
        print_status "Waiting for devnet to be ready..."
        for i in {1..30}; do
            if curl -s http://localhost:20443/v2/info > /dev/null; then
                break
            fi
            sleep 2
        done
        
        if ! curl -s http://localhost:20443/v2/info > /dev/null; then
            print_error "Devnet failed to start"
            exit 1
        fi
    fi
    
    # Deploy contracts
    if clarinet deployments apply -p deployments/devnet.devnet-plan.yaml; then
        print_success "Successfully deployed to devnet"
    else
        print_error "Devnet deployment failed"
        exit 1
    fi
}

# Function to deploy to testnet
deploy_testnet() {
    print_status "Deploying to testnet..."
    
    # Check if testnet deployment plan exists
    if [ ! -f "deployments/testnet.testnet-plan.yaml" ]; then
        print_error "Testnet deployment plan not found. Please create deployments/testnet.testnet-plan.yaml"
        exit 1
    fi
    
    # Confirm deployment
    print_warning "You are about to deploy to TESTNET. This will use real STX tokens."
    read -p "Are you sure you want to continue? (y/N): " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        print_status "Deployment cancelled"
        exit 0
    fi
    
    # Deploy contracts
    if clarinet deployments apply -p deployments/testnet.testnet-plan.yaml; then
        print_success "Successfully deployed to testnet"
    else
        print_error "Testnet deployment failed"
        exit 1
    fi
}

# Function to deploy to mainnet
deploy_mainnet() {
    print_status "Deploying to mainnet..."
    
    # Check if mainnet deployment plan exists
    if [ ! -f "deployments/mainnet.mainnet-plan.yaml" ]; then
        print_error "Mainnet deployment plan not found. Please create deployments/mainnet.mainnet-plan.yaml"
        exit 1
    fi
    
    # Multiple confirmations for mainnet
    print_warning "⚠️  WARNING: You are about to deploy to MAINNET! ⚠️"
    print_warning "This will use real STX tokens and cannot be undone."
    print_warning "Make sure you have thoroughly tested on testnet first."
    echo
    
    read -p "Type 'DEPLOY TO MAINNET' to confirm: " confirmation
    if [ "$confirmation" != "DEPLOY TO MAINNET" ]; then
        print_status "Deployment cancelled"
        exit 0
    fi
    
    read -p "Are you absolutely sure? (y/N): " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        print_status "Deployment cancelled"
        exit 0
    fi
    
    # Deploy contracts
    if clarinet deployments apply -p deployments/mainnet.mainnet-plan.yaml; then
        print_success "Successfully deployed to mainnet"
        print_success "🎉 Congratulations! Your contracts are now live on mainnet!"
    else
        print_error "Mainnet deployment failed"
        exit 1
    fi
}

# Function to show usage
show_usage() {
    echo "Usage: $0 [NETWORK] [OPTIONS]"
    echo ""
    echo "Networks:"
    echo "  devnet     Deploy to local devnet"
    echo "  testnet    Deploy to Stacks testnet"
    echo "  mainnet    Deploy to Stacks mainnet"
    echo ""
    echo "Options:"
    echo "  --skip-checks    Skip contract checks"
    echo "  --skip-tests     Skip running tests"
    echo "  --help          Show this help message"
    echo ""
    echo "Examples:"
    echo "  $0 devnet                    # Deploy to devnet with all checks"
    echo "  $0 testnet --skip-tests      # Deploy to testnet without running tests"
    echo "  $0 mainnet                   # Deploy to mainnet with all checks"
}

# Main script logic
main() {
    local network=""
    local skip_checks=false
    local skip_tests=false
    
    # Parse arguments
    while [[ $# -gt 0 ]]; do
        case $1 in
            devnet|testnet|mainnet)
                network="$1"
                shift
                ;;
            --skip-checks)
                skip_checks=true
                shift
                ;;
            --skip-tests)
                skip_tests=true
                shift
                ;;
            --help)
                show_usage
                exit 0
                ;;
            *)
                print_error "Unknown option: $1"
                show_usage
                exit 1
                ;;
        esac
    done
    
    # Check if network is specified
    if [ -z "$network" ]; then
        print_error "Please specify a network (devnet, testnet, or mainnet)"
        show_usage
        exit 1
    fi
    
    print_status "Starting deployment to $network..."
    
    # Run pre-deployment checks
    check_dependencies
    
    if [ "$skip_checks" = false ]; then
        run_checks
    else
        print_warning "Skipping contract checks"
    fi
    
    if [ "$skip_tests" = false ]; then
        run_tests
    else
        print_warning "Skipping tests"
    fi
    
    # Deploy to specified network
    case $network in
        devnet)
            deploy_devnet
            ;;
        testnet)
            deploy_testnet
            ;;
        mainnet)
            deploy_mainnet
            ;;
    esac
    
    print_success "Deployment completed successfully! 🚀"
}

# Run main function with all arguments
main "$@"
