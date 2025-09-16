#!/bin/bash

# Whisper WebRTC Vast.ai Deployment Script
# Optimized for GPU cloud instances with external access

set -e  # Exit on any error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
NC='\033[0m' # No Color

echo -e "${PURPLE}🚀 Whisper WebRTC Vast.ai Deployment${NC}"
echo "============================================="

# Check if we're on a cloud instance
if [ -f /.dockerenv ] || grep -q container /proc/1/cgroup 2>/dev/null; then
    echo -e "${BLUE}📱 Detected containerized environment${NC}"
    CLOUD_INSTANCE=true
else
    CLOUD_INSTANCE=false
fi

# Function to detect Vast.ai instance
detect_vastai() {
    if [ -f /etc/vastai_version ] || grep -q "vast" /etc/hostname 2>/dev/null || [ -n "$VAST_INSTANCE_ID" ]; then
        return 0  # true
    else
        return 1  # false
    fi
}

# Function to get external IP
get_external_ip() {
    local ip=""
    
    # Try multiple services for reliability
    for service in "ifconfig.me" "ipecho.net/plain" "icanhazip.com" "ident.me"; do
        ip=$(timeout 5 curl -s "http://$service" 2>/dev/null | tr -d '[:space:]') || true
        if [[ $ip =~ ^[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}$ ]]; then
            echo "$ip"
            return 0
        fi
    done
    
    # Fallback to local IP
    ip=$(hostname -I | awk '{print $1}' 2>/dev/null) || echo "localhost"
    echo "$ip"
}

# Function to check required ports
check_ports() {
    local required_ports=(80 5000 8080)
    local blocked_ports=()
    
    for port in "${required_ports[@]}"; do
        if ss -tuln | grep -q ":$port "; then
            blocked_ports+=($port)
        fi
    done
    
    if [ ${#blocked_ports[@]} -gt 0 ]; then
        echo -e "${YELLOW}⚠️  Warning: Ports in use: ${blocked_ports[*]}${NC}"
        echo -e "${YELLOW}   You may need to stop other services or use different ports${NC}"
        read -p "Continue anyway? (y/N): " -n 1 -r
        echo
        if [[ ! $REPLY =~ ^[Yy]$ ]]; then
            exit 1
        fi
    fi
}

# Function to show help
show_help() {
    echo "Usage: $0 [COMMAND] [OPTIONS]"
    echo ""
    echo "Commands:"
    echo "  deploy    Deploy to Vast.ai (default)"
    echo "  start     Start existing services"
    echo "  stop      Stop all services"
    echo "  logs      Show service logs"
    echo "  status    Show status and access URLs"
    echo "  update    Update and rebuild services"
    echo "  clean     Clean up all resources"
    echo "  setup     Initial Vast.ai setup"
    echo ""
    echo "Options:"
    echo "  --jupyter    Include Jupyter notebook"
    echo "  --model=X    Whisper model size (tiny,base,small,medium,large)"
    echo "  --memory=XG  Memory limit for backend (default: 8G)"
    echo "  --help       Show this help"
    echo ""
    echo "Vast.ai Examples:"
    echo "  $0 deploy                    # Deploy with defaults"
    echo "  $0 deploy --jupyter --model=base  # Include Jupyter with base model"
    echo "  $0 status                    # Show access URLs"
    echo "  $0 logs                      # Follow all logs"
}

# Parse arguments
COMMAND=${1:-deploy}
INCLUDE_JUPYTER=false
WHISPER_MODEL="medium.en"
MEMORY_LIMIT="8G"

if [ "$COMMAND" = "--help" ] || [ "$COMMAND" = "-h" ] || [ "$COMMAND" = "help" ]; then
    show_help
    exit 0
fi

shift || true

while [[ $# -gt 0 ]]; do
    case $1 in
        --jupyter)
            INCLUDE_JUPYTER=true
            shift
            ;;
        --model=*)
            WHISPER_MODEL="${1#*=}.en"
            shift
            ;;
        --memory=*)
            MEMORY_LIMIT="${1#*=}"
            shift
            ;;
        --help|-h)
            show_help
            exit 0
            ;;
        *)
            echo -e "${RED}Unknown option: $1${NC}"
            show_help
            exit 1
            ;;
    esac
done

# Environment setup
EXTERNAL_IP=$(get_external_ip)
COMPOSE_FILE="docker-compose.vastai.yml"
COMPOSE_ARGS=""

if [ "$INCLUDE_JUPYTER" = true ]; then
    COMPOSE_ARGS="--profile jupyter"
fi

# System information
echo -e "${BLUE}🖥️  System Information:${NC}"
echo "  • OS: $(cat /etc/os-release | grep PRETTY_NAME | cut -d'"' -f2)"
echo "  • External IP: $EXTERNAL_IP"
echo "  • GPU: $(nvidia-smi --query-gpu=name --format=csv,noheader,nounits 2>/dev/null || echo 'No NVIDIA GPU detected')"
echo "  • Memory: $(free -h | grep '^Mem:' | awk '{print $2}')"
echo "  • Whisper Model: $WHISPER_MODEL"
echo "  • Memory Limit: $MEMORY_LIMIT"
if [ "$INCLUDE_JUPYTER" = true ]; then
    echo "  • Jupyter: Enabled"
fi
echo ""

# Update model in backend if different from default
if [ "$WHISPER_MODEL" != "medium.en" ]; then
    echo -e "${BLUE}🔧 Updating Whisper model to $WHISPER_MODEL...${NC}"
    sed -i "s/MODEL_NAME = \"medium.en\"/MODEL_NAME = \"$WHISPER_MODEL\"/" rwhisymp-backend/app.py
fi

# Update memory limit in compose file
if [ "$MEMORY_LIMIT" != "8G" ]; then
    echo -e "${BLUE}🔧 Setting memory limit to $MEMORY_LIMIT...${NC}"
    sed -i "s/memory: 8G/memory: $MEMORY_LIMIT/" $COMPOSE_FILE
fi

# Execute command
case $COMMAND in
    deploy|start)
        echo -e "${BLUE}🚀 Deploying Whisper WebRTC to Vast.ai...${NC}"
        
        # Check ports
        check_ports
        
        # Create necessary directories
        mkdir -p temp models notebooks ssl
        
        # Pull latest images and build
        echo -e "${BLUE}🔨 Building and starting services...${NC}"
        docker-compose -f $COMPOSE_FILE up -d --build $COMPOSE_ARGS
        
        echo -e "${GREEN}✅ Deployment completed!${NC}"
        echo ""
        echo -e "${PURPLE}🌐 Access Your Application:${NC}"
        echo "  • Main App:     http://$EXTERNAL_IP"
        echo "  • Alt Port:     http://$EXTERNAL_IP:8080"  
        echo "  • Dev Port:     http://$EXTERNAL_IP:3000"
        echo "  • Backend API:  http://$EXTERNAL_IP:5000"
        
        if [ "$INCLUDE_JUPYTER" = true ]; then
            echo "  • Jupyter Lab:  http://$EXTERNAL_IP:8888 (token: whisper-vastai)"
        fi
        
        echo ""
        echo -e "${YELLOW}⏱️  Note: Backend may take 2-3 minutes to download Whisper model on first run${NC}"
        echo -e "${BLUE}📊 Monitor with: $0 logs${NC}"
        ;;
    
    stop)
        echo -e "${YELLOW}⏹️  Stopping services...${NC}"
        docker-compose -f $COMPOSE_FILE down $COMPOSE_ARGS
        echo -e "${GREEN}✅ Services stopped${NC}"
        ;;
    
    logs)
        echo -e "${BLUE}📋 Service Logs:${NC}"
        docker-compose -f $COMPOSE_FILE logs -f --tail=100 $COMPOSE_ARGS
        ;;
    
    status)
        echo -e "${BLUE}📊 Service Status:${NC}"
        docker-compose -f $COMPOSE_FILE ps
        echo ""
        echo -e "${PURPLE}🌐 Access URLs:${NC}"
        echo "  • Main App:     http://$EXTERNAL_IP"
        echo "  • Alt Port:     http://$EXTERNAL_IP:8080"
        echo "  • Dev Port:     http://$EXTERNAL_IP:3000"
        echo "  • Backend API:  http://$EXTERNAL_IP:5000"
        
        if docker-compose -f $COMPOSE_FILE ps | grep -q whisper-jupyter; then
            echo "  • Jupyter Lab:  http://$EXTERNAL_IP:8888"
        fi
        
        echo ""
        echo -e "${BLUE}💾 Resource Usage:${NC}"
        docker stats --no-stream --format "table {{.Container}}\t{{.CPUPerc}}\t{{.MemUsage}}\t{{.NetIO}}" 2>/dev/null || echo "No containers running"
        ;;
    
    update)
        echo -e "${BLUE}🔄 Updating services...${NC}"
        docker-compose -f $COMPOSE_FILE pull
        docker-compose -f $COMPOSE_FILE up -d --build $COMPOSE_ARGS
        echo -e "${GREEN}✅ Services updated${NC}"
        ;;
    
    clean)
        echo -e "${RED}🧹 Cleaning up all resources...${NC}"
        read -p "This will remove all containers, images, and volumes. Continue? (y/N): " -n 1 -r
        echo
        if [[ $REPLY =~ ^[Yy]$ ]]; then
            docker-compose -f $COMPOSE_FILE down -v --remove-orphans
            docker system prune -af --volumes
            rm -rf temp/* models/* notebooks/*
            echo -e "${GREEN}✅ Cleanup completed${NC}"
        else
            echo -e "${YELLOW}❌ Cleanup cancelled${NC}"
        fi
        ;;
    
    setup)
        echo -e "${BLUE}🔧 Vast.ai Initial Setup${NC}"
        
        # Install Docker if needed
        if ! command -v docker &> /dev/null; then
            echo -e "${YELLOW}Installing Docker...${NC}"
            curl -fsSL https://get.docker.com | sh
            sudo usermod -aG docker $USER
            echo -e "${GREEN}✅ Docker installed${NC}"
        fi
        
        # Install Docker Compose if needed
        if ! command -v docker-compose &> /dev/null; then
            echo -e "${YELLOW}Installing Docker Compose...${NC}"
            sudo curl -L "https://github.com/docker/compose/releases/latest/download/docker-compose-$(uname -s)-$(uname -m)" -o /usr/local/bin/docker-compose
            sudo chmod +x /usr/local/bin/docker-compose
            echo -e "${GREEN}✅ Docker Compose installed${NC}"
        fi
        
        # Check NVIDIA Docker
        if ! docker run --rm --gpus all nvidia/cuda:11.0-base nvidia-smi &> /dev/null; then
            echo -e "${YELLOW}⚠️  NVIDIA Docker runtime may not be properly configured${NC}"
            echo -e "${YELLOW}   Services will run in CPU mode${NC}"
        else
            echo -e "${GREEN}✅ NVIDIA Docker runtime working${NC}"
        fi
        
        echo -e "${GREEN}🎉 Setup completed! Run: $0 deploy${NC}"
        ;;
    
    *)
        echo -e "${RED}❌ Unknown command: $COMMAND${NC}"
        show_help
        exit 1
        ;;
esac