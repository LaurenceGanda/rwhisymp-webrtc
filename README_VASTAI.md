# 🚀 Vast.ai Deployment Guide

Complete guide for deploying Whisper WebRTC on Vast.ai GPU cloud instances with optimized configurations for cloud environments.

## 🌟 Why Vast.ai?

Vast.ai is perfect for this application because:
- **🔥 Powerful GPUs**: RTX 4090, A100, H100 at competitive prices
- **⚡ Fast Deployment**: Start instances in seconds  
- **💰 Cost Effective**: Pay only for what you use
- **🌍 Global Access**: Deploy worldwide with external IPs
- **📈 Scalable**: Scale up/down based on demand

---

## 🚀 Quick Start (60 seconds)

### 1. Create Vast.ai Instance
```bash
# Recommended specs for optimal performance:
# - GPU: RTX 4090, RTX 3090, or A6000
# - RAM: 16GB+ 
# - Storage: 50GB+
# - Image: pytorch/pytorch:2.0.1-cuda11.7-cudnn8-devel
```

### 2. Upload & Deploy
```bash
# Upload this project to your instance
scp -r whisper_webrtc_backup/ root@YOUR_INSTANCE_IP:~/

# SSH into your instance  
ssh root@YOUR_INSTANCE_IP

# Navigate and deploy
cd whisper_webrtc_backup/
./deploy-vastai.sh deploy
```

### 3. Access Your App
```
🌐 Your app will be available at:
• http://YOUR_INSTANCE_IP      (Main app)
• http://YOUR_INSTANCE_IP:8080 (Alternative)  
• http://YOUR_INSTANCE_IP:5000 (Backend API)
```

---

## 📋 Detailed Setup

### Step 1: Rent Vast.ai Instance

#### Recommended Instance Specs:
| Component | Minimum | Recommended | Optimal |
|-----------|---------|-------------|---------|
| **GPU** | GTX 1080 Ti | RTX 3090 | RTX 4090 / A100 |
| **VRAM** | 8GB | 16GB | 24GB+ |
| **RAM** | 16GB | 32GB | 64GB |
| **Storage** | 25GB | 50GB | 100GB |
| **Bandwidth** | 100Mbps | 500Mbps | 1Gbps |

#### Instance Template:
```bash
# Use this search filter on Vast.ai:
gpu_ram >= 16 total_flops > 25 inet_down > 100 inet_up > 50
```

#### Recommended Docker Images:
1. **`pytorch/pytorch:2.0.1-cuda11.7-cudnn8-devel`** (Recommended)
2. **`nvidia/cuda:12.1.0-devel-ubuntu22.04`**  
3. **`runpod/pytorch:2.0.1-py3.10-cuda11.8.0-devel`**

### Step 2: Initial Instance Setup

```bash
# SSH into your instance
ssh root@YOUR_INSTANCE_IP

# Update system
apt update && apt upgrade -y

# Install essential tools
apt install -y curl wget git htop nvtop unzip

# Verify GPU
nvidia-smi

# Install Docker (if not present)
curl -fsSL https://get.docker.com | sh

# Install Docker Compose
curl -L "https://github.com/docker/compose/releases/latest/download/docker-compose-$(uname -s)-$(uname -m)" -o /usr/local/bin/docker-compose
chmod +x /usr/local/bin/docker-compose
```

### Step 3: Deploy Application

#### Option A: Direct Upload
```bash
# From your local machine:
scp -r whisper_webrtc_backup/ root@YOUR_INSTANCE_IP:~/
ssh root@YOUR_INSTANCE_IP
cd whisper_webrtc_backup/
./deploy-vastai.sh deploy
```

#### Option B: Git Clone
```bash
# On your Vast.ai instance:
git clone YOUR_REPOSITORY_URL whisper_webrtc_backup
cd whisper_webrtc_backup/
./deploy-vastai.sh deploy
```

---

## 🎛️ Advanced Configuration

### Custom Whisper Models

```bash
# Deploy with different model sizes:
./deploy-vastai.sh deploy --model=tiny     # Fastest, least accurate
./deploy-vastai.sh deploy --model=base     # Good balance  
./deploy-vastai.sh deploy --model=small    # Better accuracy
./deploy-vastai.sh deploy --model=medium   # Default
./deploy-vastai.sh deploy --model=large    # Most accurate, slower
```

### Memory Optimization

```bash
# For instances with limited RAM:
./deploy-vastai.sh deploy --memory=4G --model=base

# For high-performance instances:  
./deploy-vastai.sh deploy --memory=16G --model=large
```

### Include Jupyter Notebook

```bash
# Deploy with Jupyter for experimentation:
./deploy-vastai.sh deploy --jupyter

# Access at: http://YOUR_INSTANCE_IP:8888
# Default token: whisper-vastai
```

---

## 🔧 Management Commands

### Basic Operations
```bash
./deploy-vastai.sh status    # Check service status & URLs
./deploy-vastai.sh logs      # View real-time logs  
./deploy-vastai.sh stop      # Stop all services
./deploy-vastai.sh start     # Start services
./deploy-vastai.sh update    # Update and rebuild
```

### Monitoring
```bash
# System resources
htop           # CPU/Memory usage
nvtop          # GPU usage  
df -h          # Disk usage

# Container stats
docker stats   # Real-time container metrics

# Service logs
./deploy-vastai.sh logs whisper-backend   # Backend only
./deploy-vastai.sh logs whisper-frontend  # Frontend only
```

### Cleanup
```bash
./deploy-vastai.sh clean    # Remove all containers/images
```

---

## 🌐 Network & Access

### Port Configuration
| Port | Service | Description |
|------|---------|-------------|
| **80** | Frontend | Main application |
| **8080** | Frontend | Alternative access |  
| **3000** | Frontend | Development port |
| **5000** | Backend | Whisper API |
| **8888** | Jupyter | Notebook (optional) |

### Firewall Setup (if needed)
```bash
# Ubuntu/Debian:  
ufw allow 80,8080,3000,5000,8888/tcp

# CentOS/RHEL:
firewall-cmd --add-port={80,8080,3000,5000,8888}/tcp --permanent
firewall-cmd --reload
```

### Custom Domain (Optional)
```bash
# Point your domain to the instance IP
# Update nginx config with your domain
sed -i 's/server_name _;/server_name yourdomain.com;/' \
    rwhisymp-frontend/nginx.vastai.conf
    
# Redeploy
./deploy-vastai.sh update
```

---

## 🚀 Performance Optimization

### GPU Utilization
```bash
# Monitor GPU usage during transcription:
watch -n 1 nvidia-smi

# Expected usage:
# - Model loading: 2-4GB VRAM  
# - Active transcription: 50-80% GPU utilization
# - Idle: <5% GPU utilization
```

### Memory Management
```bash
# Monitor memory usage:
free -h
docker stats

# If running out of memory:
# 1. Use smaller Whisper model
# 2. Increase instance RAM  
# 3. Reduce Docker memory limits
```

### Network Optimization
```bash
# Test bandwidth to your location:
curl -s https://raw.githubusercontent.com/sivel/speedtest-cli/master/speedtest.py | python3

# For low bandwidth:
# - Use smaller Whisper models
# - Enable aggressive compression
# - Reduce audio chunk frequency
```

---

## 🐛 Troubleshooting

### Common Issues

#### 1. "GPU not detected"
```bash
# Check NVIDIA drivers:
nvidia-smi

# Install NVIDIA Docker runtime:
distribution=$(. /etc/os-release;echo $ID$VERSION_ID)
curl -s -L https://nvidia.github.io/nvidia-docker/gpgkey | sudo apt-key add -
curl -s -L https://nvidia.github.io/nvidia-docker/$distribution/nvidia-docker.list | sudo tee /etc/apt/sources.list.d/nvidia-docker.list
sudo apt-get update && sudo apt-get install -y nvidia-docker2
sudo systemctl restart docker

# Test GPU access:
docker run --rm --gpus all nvidia/cuda:11.0-base nvidia-smi
```

#### 2. "Connection refused" 
```bash
# Check if services are running:
./deploy-vastai.sh status

# Check port accessibility:
netstat -tlnp | grep -E ':(80|5000|8080)'

# Restart services:
./deploy-vastai.sh stop
./deploy-vastai.sh start
```

#### 3. "Out of memory"
```bash
# Check available memory:
free -h
docker stats

# Solutions:
./deploy-vastai.sh deploy --memory=4G --model=base  # Use smaller config
# Or upgrade to larger instance
```

#### 4. "Model download slow/fails"
```bash
# Check internet speed:
speedtest-cli

# Pre-download model:
docker run --rm --gpus all -v $(pwd)/models:/models \
  pytorch/pytorch:2.0.1-cuda11.7-cudnn8-devel \
  bash -c "pip install openai-whisper && python -c 'import whisper; whisper.load_model(\"base.en\", download_root=\"/models\")'"
```

#### 5. "Frontend not loading"
```bash
# Check frontend logs:
./deploy-vastai.sh logs whisper-frontend

# Common fixes:
# - Clear browser cache
# - Try different port (8080, 3000)
# - Check nginx configuration
# - Verify external IP access
```

---

## 💡 Performance Tips

### 1. Choose Right Model Size
```bash
# Performance vs Quality trade-off:
tiny.en    # ~39x realtime, lowest quality
base.en    # ~16x realtime, good quality  
small.en   # ~6x realtime, better quality
medium.en  # ~2x realtime, high quality
large      # ~1x realtime, best quality
```

### 2. Optimize for Your Use Case
```bash
# Real-time applications:
./deploy-vastai.sh deploy --model=base --memory=4G

# High accuracy needed:  
./deploy-vastai.sh deploy --model=large --memory=12G

# Development/testing:
./deploy-vastai.sh deploy --model=tiny --jupyter
```

### 3. Monitor Costs
```bash
# Check current costs in Vast.ai console
# Set spending limits
# Use instances with good $/performance ratio

# Recommended cost-effective GPUs:
# - RTX 3090: Great performance/price
# - RTX 4090: Best overall performance  
# - A6000: Reliable enterprise option
```

---

## 📊 Monitoring & Analytics

### Service Health
```bash
# Health check endpoints:
curl http://YOUR_IP/health          # Frontend health
curl http://YOUR_IP:5000/           # Backend health

# Automated monitoring script:
cat > monitor.sh << 'EOF'
#!/bin/bash
while true; do
    echo "=== $(date) ==="
    echo "GPU: $(nvidia-smi --query-gpu=utilization.gpu --format=csv,noheader)%"
    echo "Memory: $(free | grep Mem | awk '{printf "%.1f%%", $3/$2 * 100.0}')"
    echo "Containers: $(docker ps --format 'table {{.Names}}\t{{.Status}}')"
    echo ""
    sleep 30
done
EOF
chmod +x monitor.sh
./monitor.sh
```

### Performance Metrics
```bash
# Transcription latency test:
curl -X POST http://YOUR_IP:5000/api/test \
     -H "Content-Type: application/json" \
     -d '{"text": "performance test"}'

# WebSocket connection test:
node -e "
const io = require('socket.io-client');
const socket = io('http://YOUR_IP:5000');
socket.on('connect', () => console.log('✅ WebSocket connected'));
socket.on('disconnect', () => console.log('❌ WebSocket disconnected'));
"
```

---

## 🔐 Security Best Practices

### 1. Change Default Passwords
```bash
# Update Jupyter token:
sed -i 's/whisper-vastai/YOUR_SECURE_TOKEN/' docker-compose.vastai.yml
./deploy-vastai.sh update
```

### 2. Enable HTTPS (Production)
```bash
# Get SSL certificates (Let's Encrypt):
apt install certbot
certbot certonly --standalone -d yourdomain.com

# Copy certificates:
cp /etc/letsencrypt/live/yourdomain.com/fullchain.pem ssl/
cp /etc/letsencrypt/live/yourdomain.com/privkey.pem ssl/

# Deploy with HTTPS:  
./deploy-vastai.sh deploy --prod
```

### 3. Restrict Access
```bash
# IP whitelist in nginx.vastai.conf:
# Add to server block:
allow YOUR_IP_ADDRESS;
deny all;
```

---

## 📈 Scaling & Production

### Horizontal Scaling
```bash
# Deploy multiple instances:
# 1. Create multiple Vast.ai instances
# 2. Use load balancer (nginx, cloudflare)
# 3. Distribute traffic across instances

# Load balancer config example:
upstream whisper_backends {
    server INSTANCE_1_IP:5000;
    server INSTANCE_2_IP:5000; 
    server INSTANCE_3_IP:5000;
}
```

### Auto-scaling Script
```bash
cat > autoscale.py << 'EOF'  
#!/usr/bin/env python3
import requests
import subprocess
import time

def check_load():
    # Monitor CPU/GPU usage
    # Scale up if > 80% for 5 minutes
    # Scale down if < 20% for 10 minutes
    pass

def scale_up():
    # API call to create new Vast.ai instance
    # Deploy application automatically
    pass

def scale_down():
    # Gracefully shutdown excess instances
    pass

while True:
    check_load()
    time.sleep(60)
EOF
```

---

## 💰 Cost Optimization

### Instance Selection Tips
```bash
# Sort by price/performance on Vast.ai:
# 1. Filter by minimum requirements
# 2. Sort by $/hour
# 3. Check reliability score  
# 4. Verify geolocation for latency

# Cost-effective configurations:
./deploy-vastai.sh deploy --model=base --memory=6G  # ~$0.20/hr
./deploy-vastai.sh deploy --model=medium           # ~$0.40/hr  
./deploy-vastai.sh deploy --model=large --memory=12G # ~$0.80/hr
```

### Auto-shutdown
```bash
# Auto-shutdown after inactivity:
cat > auto_shutdown.sh << 'EOF'
#!/bin/bash
IDLE_TIME=3600  # 1 hour in seconds
while true; do
    CONNECTIONS=$(ss -tuln | grep -c ':80\|:5000')
    if [ $CONNECTIONS -eq 0 ]; then
        echo "No active connections for $IDLE_TIME seconds, shutting down..."
        ./deploy-vastai.sh clean
        sudo shutdown -h now
    fi
    sleep $IDLE_TIME
done
EOF
```

---

## 🤝 Community & Support

### Getting Help
- **Discord**: Join Vast.ai community Discord  
- **Forum**: Post on Vast.ai Reddit community
- **Documentation**: Check official Vast.ai docs
- **GitHub Issues**: Report bugs in this repository

### Contributing
```bash
# Fork this repository
# Make improvements  
# Submit pull request
# Add your optimization tips!
```

---

## 🎉 You're Ready!

Your Whisper WebRTC application is now optimized for Vast.ai deployment! 

### Next Steps:
1. **🚀 Deploy**: `./deploy-vastai.sh deploy`
2. **📊 Monitor**: `./deploy-vastai.sh status` 
3. **🔧 Optimize**: Adjust model size based on performance needs
4. **📈 Scale**: Add more instances as needed
5. **💰 Save**: Use auto-shutdown for cost control

**Happy transcribing! 🎙️→📝**