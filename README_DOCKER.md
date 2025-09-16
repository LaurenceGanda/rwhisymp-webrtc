# 🐳 Docker Deployment Guide

Complete containerized deployment of the Whisper WebRTC application using Docker and Docker Compose.

## Quick Start

### Prerequisites
- **Docker**: Version 20.10+ 
- **Docker Compose**: Version 2.0+
- **NVIDIA Docker** (optional): For GPU acceleration

### 1. One-Command Deployment
```bash
./docker-run.sh up
```

### 2. Access the Application
- **Main App**: http://localhost
- **Alternative**: http://localhost:8080
- **Backend API**: http://localhost:5000

## Deployment Options

### CPU-Only Deployment
```bash
./docker-run.sh up --cpu
```

### GPU-Accelerated Deployment  
```bash
./docker-run.sh up --gpu
```
*Requires NVIDIA Docker runtime*

### Production Deployment
```bash
./docker-run.sh up --prod
```
*Includes HTTPS support (requires SSL certificates)*

## Docker Script Commands

### Basic Operations
```bash
./docker-run.sh build      # Build images
./docker-run.sh up         # Start services
./docker-run.sh down       # Stop services
./docker-run.sh restart    # Restart services
```

### Monitoring & Debugging
```bash
./docker-run.sh status     # Show container status
./docker-run.sh logs       # Follow all logs
./docker-run.sh logs whisper-backend  # Backend logs only
```

### Maintenance
```bash
./docker-run.sh clean      # Remove everything (with confirmation)
```

## Architecture Overview

```
┌─────────────────────────────────────┐
│              Docker Host            │
├─────────────────────────────────────┤
│  ┌─────────────────┐  Port 80/8080  │
│  │ whisper-frontend│ ◄─────────────  │
│  │   (nginx)       │                │
│  └─────────────────┘                │
│         │                           │
│         │ whisper-network            │
│         ▼                           │
│  ┌─────────────────┐  Port 5000     │
│  │ whisper-backend │ ◄─────────────  │
│  │ (flask+whisper) │                │
│  └─────────────────┘                │
└─────────────────────────────────────┘
```

## Service Configuration

### Frontend Service (whisper-frontend)
- **Base**: nginx:alpine
- **Build**: Multi-stage with Node.js 18
- **Ports**: 80, 8080
- **Features**: 
  - Gzip compression
  - Static asset caching
  - Socket.IO proxy to backend
  - Health checks

### Backend Service (whisper-backend)
- **Base**: nvidia/cuda:12.1.0-runtime-ubuntu22.04
- **Ports**: 5000
- **Features**:
  - OpenAI Whisper model
  - GPU acceleration (CUDA)
  - Socket.IO server
  - CORS enabled
  - Health checks

## Environment Variables

### Backend
- `PYTHONUNBUFFERED=1`: Python output buffering
- `DEVICE=cuda|cpu`: Processing device selection

### Frontend  
- `VITE_BACKEND_URL`: Backend service URL (auto-detected)

## Volume Mounts

### Temporary Files
```yaml
volumes:
  - ./temp:/tmp  # Audio processing temp files
```

### SSL Certificates (Production)
```yaml
volumes:
  - ./ssl:/etc/nginx/ssl:ro  # HTTPS certificates
```

## Network Configuration

### Docker Network
- **Name**: `whisper-network`
- **Type**: Bridge network
- **DNS**: Service discovery enabled

### Internal Communication
- Frontend → Backend: `http://whisper-backend:5000`
- Auto-detection for external requests

## GPU Support

### Requirements
1. **NVIDIA GPU** with CUDA support
2. **NVIDIA Docker runtime**:
```bash
# Install NVIDIA Docker (Ubuntu)
curl -fsSL https://nvidia.github.io/libnvidia-container/gpgkey | sudo gpg --dearmor -o /usr/share/keyrings/nvidia-container-toolkit-keyring.gpg
curl -s -L https://nvidia.github.io/libnvidia-container/stable/deb/nvidia-container-toolkit.list | sed 's#deb https://#deb [signed-by=/usr/share/keyrings/nvidia-container-toolkit-keyring.gpg] https://#g' | sudo tee /etc/apt/sources.list.d/nvidia-container-toolkit.list
sudo apt-get update && sudo apt-get install -y nvidia-container-toolkit
sudo systemctl restart docker
```

### GPU Configuration
Docker Compose automatically configures:
```yaml
deploy:
  resources:
    reservations:
      devices:
        - driver: nvidia
          count: 1
          capabilities: [gpu]
```

## Troubleshooting

### Common Issues

#### 1. Port Conflicts
```bash
# Check if ports are in use
sudo netstat -tlnp | grep -E ':(80|8080|5000)'

# Kill conflicting processes or change ports in docker-compose.yml
```

#### 2. GPU Not Detected
```bash
# Check NVIDIA Docker installation
docker run --rm --gpus all nvidia/cuda:11.0-base nvidia-smi

# Force CPU mode if needed
./docker-run.sh up --cpu
```

#### 3. Build Failures
```bash
# Check Docker daemon
systemctl status docker

# Clean build cache
docker system prune -a

# Rebuild from scratch
./docker-run.sh clean
./docker-run.sh build
```

#### 4. Frontend Connection Issues
- Check browser console for Socket.IO errors
- Verify backend health: `curl http://localhost:5000`
- Check service logs: `./docker-run.sh logs`

#### 5. Memory Issues
```bash
# Check available memory
free -h

# Reduce Whisper model size in backend/app.py:
MODEL_NAME = "base.en"  # Instead of "medium.en"
```

## Performance Optimization

### Backend Optimization
- **Model Size**: Use smaller models (`tiny`, `base`) for faster processing
- **Memory Limit**: Set Docker memory limits for constrained environments
- **CPU Cores**: Adjust `cpus` in docker-compose.yml

### Frontend Optimization  
- **Build Optimization**: Multi-stage build reduces image size
- **Nginx Caching**: Static assets cached for 1 year
- **Gzip Compression**: Reduces transfer size

## Production Deployment

### HTTPS Setup
1. **Obtain SSL certificates**:
```bash
mkdir ssl
# Copy your certificates to ssl/ directory
# - ssl/cert.pem
# - ssl/key.pem
```

2. **Deploy with HTTPS**:
```bash
./docker-run.sh up --prod
```

### Security Considerations
- **CORS**: Restrict origins in production
- **SSL/TLS**: Always use HTTPS in production
- **Secrets**: Use Docker secrets for sensitive data
- **Updates**: Regularly update base images

### Monitoring
- **Logs**: Centralized logging with ELK stack
- **Metrics**: Prometheus + Grafana
- **Health**: Built-in health checks

## Resource Requirements

### Minimum Requirements
- **CPU**: 2 cores
- **RAM**: 4GB  
- **Storage**: 10GB
- **Network**: 1Mbps

### Recommended (with GPU)
- **CPU**: 4+ cores
- **RAM**: 8GB+
- **GPU**: NVIDIA with 4GB+ VRAM
- **Storage**: 20GB SSD
- **Network**: 10Mbps+

## License

Docker configuration is provided under the same license as the main application.