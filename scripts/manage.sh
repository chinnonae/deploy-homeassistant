#!/bin/bash
# Home Assistant Management Script
# Usage: ./scripts/manage.sh {deploy|build|start|stop|restart|logs|status|help}

set -e

# Configuration
DEPLOY_HOST="root@ha.c3n.one"
DEPLOY_PATH="/opt/homeassistant"
PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Helper functions
log_info() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

log_warn() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Check if .env exists on VM
check_env() {
    log_info "Checking if .env exists on VM..."
    if ssh "$DEPLOY_HOST" "[ -f $DEPLOY_PATH/.env ]"; then
        log_info ".env file exists on VM"
        return 0
    else
        log_warn ".env file not found on VM"
        log_info "Please create .env file on the VM with required variables:"
        log_info "  ssh $DEPLOY_HOST"
        log_info "  cd $DEPLOY_PATH"
        log_info "  cp .env.example .env"
        log_info "  nano .env  # Edit with your actual values"
        return 1
    fi
}

# Deploy function
deploy() {
    log_info "Starting deployment to $DEPLOY_HOST:$DEPLOY_PATH"
    
    # Create deployment directory
    log_info "Creating deployment directory on VM..."
    ssh "$DEPLOY_HOST" "mkdir -p $DEPLOY_PATH"
    
    # Copy files to VM
    log_info "Copying files to VM..."
    rsync -avz --progress \
        --exclude='.git' \
        --exclude='caddy/data' \
        --exclude='caddy/logs' \
        --exclude='caddy/config' \
        --exclude='homeassistant/config' \
        --exclude='.env' \
        "$PROJECT_DIR/" "$DEPLOY_HOST:$DEPLOY_PATH/"
    
    log_info "Files copied successfully"
    log_info ""
    log_warn "Next steps:"
    log_info "1. Create .env file on VM with your actual credentials"
    log_info "2. Run: ./scripts/manage.sh build"
    log_info "3. Run: ./scripts/manage.sh start"
}

# Build function
build() {
    log_info "Building containers on VM..."
    
    if ! check_env; then
        log_error "Cannot build without .env file"
        exit 1
    fi
    
    ssh "$DEPLOY_HOST" "cd $DEPLOY_PATH && docker compose build"
    log_info "Build completed successfully"
}

# Start function
start() {
    log_info "Starting services on VM..."
    
    if ! check_env; then
        log_error "Cannot start without .env file"
        exit 1
    fi
    
    ssh "$DEPLOY_HOST" "cd $DEPLOY_PATH && docker compose up -d"
    log_info "Services started successfully"
    log_info ""
    log_info "Check status with: ./scripts/manage.sh status"
}

# Stop function
stop() {
    log_info "Stopping services on VM..."
    ssh "$DEPLOY_HOST" "cd $DEPLOY_PATH && docker compose down"
    log_info "Services stopped successfully"
}

# Restart function
restart() {
    log_info "Restarting services on VM..."
    ssh "$DEPLOY_HOST" "cd $DEPLOY_PATH && docker compose restart"
    log_info "Services restarted successfully"
}

# Logs function
logs() {
    log_info "Viewing logs from VM (Ctrl+C to exit)..."
    ssh -t "$DEPLOY_HOST" "cd $DEPLOY_PATH && docker compose logs -f $2"
}

# Status function
status() {
    log_info "Checking container status on VM..."
    ssh "$DEPLOY_HOST" "cd $DEPLOY_PATH && docker compose ps"
}

# Help function
show_help() {
    cat << EOF
Home Assistant Management Script

Usage: $0 {command}

Commands:
  deploy    Deploy files to VM (does not start services)
  build     Build containers on VM
  start     Start all services on VM
  stop      Stop all services on VM
  restart   Restart all services on VM
  logs      View logs (optionally specify service: logs caddy)
  status    Check container status
  help      Show this help message

Examples:
  $0 deploy              # Deploy files to VM
  $0 build               # Build containers
  $0 start               # Start services
  $0 logs                # View all logs
  $0 logs caddy          # View caddy logs only
  $0 status              # Check status

Configuration:
  Host: $DEPLOY_HOST
  Path: $DEPLOY_PATH

EOF
}

# Main script
case "$1" in
    deploy)
        deploy
        ;;
    build)
        build
        ;;
    start)
        start
        ;;
    stop)
        stop
        ;;
    restart)
        restart
        ;;
    logs)
        logs "$@"
        ;;
    status)
        status
        ;;
    help|--help|-h)
        show_help
        ;;
    *)
        log_error "Unknown command: $1"
        echo ""
        show_help
        exit 1
        ;;
esac
