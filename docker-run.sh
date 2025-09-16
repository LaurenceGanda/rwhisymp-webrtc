#!/bin/bash

# Whisper WebRTC Docker Deployment Script
# Builds and runs the integrated application using Docker Compose

set -e  # Exit on any error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${BLUE}🐳 Whisper WebRTC Docker Deployment${NC}"
echo "==========================================="

# Check if Docker and Docker Compose are installed
if ! command -v docker &> /dev/null; then
    echo -e "${RED}❌ Docker is not installed. Please install Docker first.${NC}"
    exit 1
fi

if ! command -v docker-compose &> /dev/null && ! docker compose version &> /dev/null; then
    echo -e "${RED}❌ Docker Compose is not installed. Please install Docker Compose first.${NC}"
    exit 1
fi

# Check for NVIDIA GPU support
GPU_SUPPORT=false
if command -v nvidia-smi &> /dev/null && nvidia-smi &> /dev/null; then
    GPU_SUPPORT=true
    echo -e "${GREEN}✅ NVIDIA GPU detected - enabling CUDA support${NC}"
else
    echo -e "${YELLOW}⚠️  No NVIDIA GPU detected - using CPU mode${NC}"
    echo -e "${YELLOW}   To use GPU, install NVIDIA Docker runtime: https://github.com/NVIDIA/nvidia-docker${NC}"
fi

# Create necessary directories
echo -e "${BLUE}📁 Creating directories...${NC}"
mkdir -p temp ssl

# Function to show help
show_help() {
    echo "Usage: $0 [COMMAND] [OPTIONS]"
    echo ""
    echo "Commands:"
    echo "  build     Build the Docker images"
    echo "  up        Start the services (builds if needed)"
    echo "  down      Stop and remove containers"
    echo "  restart   Restart all services"
    echo "  logs      Show service logs"
    echo "  status    Show container status"
    echo "  clean     Remove all containers, images, and volumes"
    echo ""
    echo "Options:"
    echo "  --cpu     Force CPU-only mode (disable GPU)"
    echo "  --gpu     Force GPU mode (requires NVIDIA Docker)"
    echo "  --prod    Run with production profile (HTTPS)"
    echo "  --dev     Run in development mode"
    echo ""
    echo "Examples:"
    echo "  $0 up              # Start all services"
    echo "  $0 up --cpu        # Start without GPU"
    echo "  $0 logs whisper-backend  # Show backend logs"
    echo "  $0 down            # Stop all services"
    echo "  $0 clean           # Clean everything"
}

# Parse command line arguments
COMMAND=${1:-up}

# Handle help first
if [ "$COMMAND" = "--help" ] || [ "$COMMAND" = "-h" ] || [ "$COMMAND" = "help" ]; then
    show_help
    exit 0
fi

COMPOSE_FILE="docker-compose.yml"
COMPOSE_ARGS=""
BUILD_ARGS=""

shift || true  # Remove first argument (command)

while [[ $# -gt 0 ]]; do
    case $1 in
        --cpu)
            GPU_SUPPORT=false
            echo -e "${YELLOW}🔧 Forcing CPU-only mode${NC}"
            shift
            ;;
        --gpu)
            GPU_SUPPORT=true
            echo -e "${GREEN}🔧 Forcing GPU mode${NC}"
            shift
            ;;
        --prod)
            COMPOSE_ARGS="--profile production"
            echo -e "${BLUE}🔧 Production mode enabled${NC}"
            shift
            ;;
        --dev)
            echo -e "${BLUE}🔧 Development mode enabled${NC}"
            shift
            ;;
        --help|-h)
            show_help
            exit 0
            ;;
        *)
            COMPOSE_ARGS="$COMPOSE_ARGS $1"
            shift
            ;;
    esac
done

# Modify docker-compose.yml for CPU-only if needed
if [ "$GPU_SUPPORT" = false ]; then
    echo -e "${YELLOW}🔧 Configuring for CPU-only deployment...${NC}"
    # Create a temporary compose file without GPU settings
    sed -e '/deploy:/,+6d' -e 's/DEVICE=cuda/DEVICE=cpu/' docker-compose.yml > docker-compose.cpu.yml
    COMPOSE_FILE="docker-compose.cpu.yml"
fi

# Execute the requested command
case $COMMAND in
    build)
        echo -e "${BLUE}🔨 Building Docker images...${NC}"
        docker-compose -f $COMPOSE_FILE build $COMPOSE_ARGS
        ;;
    
    up)
        echo -e "${BLUE}🚀 Starting Whisper WebRTC services...${NC}"
        docker-compose -f $COMPOSE_FILE up -d --build $COMPOSE_ARGS
        
        echo -e "${GREEN}✅ Services started successfully!${NC}"
        echo ""
        echo -e "${BLUE}🌐 Access Points:${NC}"
        echo "  • Main Application: http://localhost"
        echo "  • Alternative Port: http://localhost:8080" 
        echo "  • Backend API: http://localhost:5000"
        echo ""
        echo -e "${BLUE}📊 Service Status:${NC}"
        docker-compose -f $COMPOSE_FILE ps
        echo ""
        echo -e "${YELLOW}💡 Useful Commands:${NC}"
        echo "  • View logs: ./docker-run.sh logs"
        echo "  • Stop services: ./docker-run.sh down"
        echo "  • Service status: ./docker-run.sh status"
        ;;
    
    down)
        echo -e "${YELLOW}⏹️  Stopping services...${NC}"
        docker-compose -f $COMPOSE_FILE down $COMPOSE_ARGS
        echo -e "${GREEN}✅ Services stopped${NC}"
        ;;
    
    restart)
        echo -e "${YELLOW}🔄 Restarting services...${NC}"
        docker-compose -f $COMPOSE_FILE restart $COMPOSE_ARGS
        echo -e "${GREEN}✅ Services restarted${NC}"
        ;;
    
    logs)
        echo -e "${BLUE}📋 Service Logs:${NC}"
        docker-compose -f $COMPOSE_FILE logs -f $COMPOSE_ARGS
        ;;
    
    status)
        echo -e "${BLUE}📊 Container Status:${NC}"
        docker-compose -f $COMPOSE_FILE ps
        echo ""
        echo -e "${BLUE}💾 Resource Usage:${NC}"
        docker stats --no-stream whisper-frontend whisper-backend 2>/dev/null || echo "Containers not running"
        ;;
    
    clean)
        echo -e "${RED}🧹 Cleaning up Docker resources...${NC}"
        read -p "This will remove all containers, images, and volumes. Continue? (y/N): " -n 1 -r
        echo
        if [[ $REPLY =~ ^[Yy]$ ]]; then
            docker-compose -f $COMPOSE_FILE down -v --remove-orphans
            docker system prune -a --volumes -f
            echo -e "${GREEN}✅ Cleanup completed${NC}"
        else
            echo -e "${YELLOW}❌ Cleanup cancelled${NC}"
        fi
        ;;
    
    *)
        echo -e "${RED}❌ Unknown command: $COMMAND${NC}"
        show_help
        exit 1
        ;;
esac

# Clean up temporary file
if [ -f "docker-compose.cpu.yml" ]; then
    rm docker-compose.cpu.yml
fi

echo -e "${GREEN}🎉 Docker operation completed!${NC}"