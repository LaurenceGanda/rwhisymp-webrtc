# 🎙️ Whisper WebRTC - AI Speech Recognition

A professional, real-time speech-to-text application combining **OpenAI Whisper AI** with a modern **React frontend**, connected via **Socket.IO** for seamless real-time audio streaming.

![Whisper WebRTC Demo](https://img.shields.io/badge/Status-Production%20Ready-success)
![License](https://img.shields.io/badge/License-MIT-blue)
![Docker](https://img.shields.io/badge/Docker-Ready-2496ED)
![Vast.ai](https://img.shields.io/badge/Vast.ai-Optimized-purple)

## 🌟 Features

- **🔥 OpenAI Whisper AI**: State-of-the-art speech recognition
- **⚡ Real-time Processing**: Live audio streaming with Socket.IO
- **🎨 Professional UI**: Modern React interface with audio visualization
- **🐳 Docker Ready**: One-command deployment
- **☁️ Cloud Optimized**: Vast.ai GPU cloud deployment
- **📱 Responsive Design**: Works on desktop and mobile
- **🔧 Configurable**: Multiple Whisper model sizes
- **💾 Export Features**: Download transcriptions as text files

## 🚀 Quick Start

### 1. Local Development
```bash
git clone https://github.com/YOUR_USERNAME/whisper-webrtc.git
cd whisper-webrtc/
./start_services.sh
```

### 2. Docker Deployment
```bash
git clone https://github.com/YOUR_USERNAME/whisper-webrtc.git
cd whisper-webrtc/
./docker-run.sh up
```

### 3. Vast.ai Cloud Deployment ⭐ **RECOMMENDED**
```bash
# On your Vast.ai instance:
git clone https://github.com/YOUR_USERNAME/whisper-webrtc.git
cd whisper-webrtc/
./deploy-vastai.sh deploy
```

## 🌐 Access Points

| Deployment | Frontend | Backend | Jupyter |
|------------|----------|---------|---------|
| **Local Dev** | http://localhost:8080 | http://localhost:5000 | - |
| **Docker** | http://localhost | http://localhost:5000 | - |
| **Vast.ai** | http://YOUR_IP | http://YOUR_IP:5000 | http://YOUR_IP:8888 |

## 📋 Requirements

### Local Development
- Python 3.8+ with pip
- Node.js 18+ (or Bun/Yarn)
- FFmpeg
- CUDA GPU (optional, will fallback to CPU)

### Docker Deployment
- Docker 20.10+
- Docker Compose 2.0+
- NVIDIA Docker (for GPU acceleration)

### Vast.ai Cloud
- Vast.ai account
- Recommended: RTX 3090/4090, 16GB+ RAM

## 🎛️ Configuration Options

### Whisper Model Sizes
```bash
# Fast & lightweight
./deploy-vastai.sh deploy --model=tiny    # ~39x realtime

# Balanced performance  
./deploy-vastai.sh deploy --model=base    # ~16x realtime

# High accuracy
./deploy-vastai.sh deploy --model=large   # ~1x realtime
```

### Memory Optimization
```bash
# Low memory instances
./deploy-vastai.sh deploy --memory=4G --model=base

# High performance instances
./deploy-vastai.sh deploy --memory=16G --model=large
```

### Development Mode
```bash
# Include Jupyter notebook
./deploy-vastai.sh deploy --jupyter
```

## 🏗️ Architecture

```
┌─────────────────┐    WebSocket/HTTP    ┌──────────────────┐
│                 │ ◄──────────────────► │                  │
│   React Frontend│    Socket.IO         │  Flask Backend   │
│   (Port 8080)   │    Audio Streaming   │   (Port 5000)    │
│                 │                      │                  │
└─────────────────┘                      └──────────────────┘
         │                                         │
         │                                         │
         ▼                                         ▼
┌─────────────────┐                      ┌──────────────────┐
│ MediaRecorder   │                      │  OpenAI Whisper  │
│ WebM Audio      │                      │  + FFmpeg        │
│ Browser API     │                      │  + PyTorch       │
└─────────────────┘                      └──────────────────┘
```

## 🔧 Management Commands

```bash
# Vast.ai Cloud
./deploy-vastai.sh status    # Check status & URLs
./deploy-vastai.sh logs      # View real-time logs
./deploy-vastai.sh stop      # Stop services
./deploy-vastai.sh clean     # Full cleanup

# Local Docker
./docker-run.sh up           # Start services
./docker-run.sh down         # Stop services
./docker-run.sh logs         # View logs
```

## 💡 Performance Tips

### Real-time Applications
- Use `base` or `small` models
- Ensure good internet connectivity
- Use instances with >= 16GB RAM

### High Accuracy Needs
- Use `large` model
- Increase memory allocation
- Use high-end GPUs (RTX 4090, A100)

### Cost Optimization
- Use smaller models for development
- Enable auto-shutdown scripts
- Monitor GPU utilization

## 🐛 Troubleshooting

### Common Issues

**GPU Not Detected**
```bash
nvidia-smi  # Check GPU
./deploy-vastai.sh deploy --model=base  # Use CPU fallback
```

**Connection Issues**
```bash
./deploy-vastai.sh status  # Check service status
curl http://YOUR_IP:5000   # Test backend
```

**Memory Issues**
```bash
./deploy-vastai.sh deploy --memory=4G --model=tiny  # Reduce resources
```

## 📊 Performance Benchmarks

| Model | Speed | VRAM | Accuracy | Best Use Case |
|-------|-------|------|----------|---------------|
| tiny.en | 39x realtime | 1GB | Basic | Development |
| base.en | 16x realtime | 2GB | Good | Production |
| small.en | 6x realtime | 3GB | Better | Balanced |
| medium.en | 2x realtime | 5GB | High | Quality focus |
| large | 1x realtime | 10GB | Best | Maximum accuracy |

## 📚 Documentation

- **[Vast.ai Deployment](README_VASTAI.md)**: Complete cloud deployment guide
- **[Docker Setup](README_DOCKER.md)**: Local Docker deployment
- **[Integration Details](README_INTEGRATION.md)**: Socket.IO technical details
- **[Quick Reference](VASTAI_CHECKLIST.md)**: Fast deployment checklist

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Submit a pull request

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🙏 Acknowledgments

- **OpenAI Whisper**: For state-of-the-art speech recognition
- **Vast.ai**: For affordable GPU cloud computing
- **React & TypeScript**: For the modern frontend framework
- **Socket.IO**: For real-time communication

---

## 🚀 Deploy Now

Ready to get started? Choose your deployment method:

```bash
# 🌩️ Cloud GPU (Recommended)
git clone https://github.com/YOUR_USERNAME/whisper-webrtc.git
cd whisper-webrtc && ./deploy-vastai.sh deploy

# 🐳 Local Docker  
git clone https://github.com/YOUR_USERNAME/whisper-webrtc.git
cd whisper-webrtc && ./docker-run.sh up

# 💻 Development
git clone https://github.com/YOUR_USERNAME/whisper-webrtc.git  
cd whisper-webrtc && ./start_services.sh
```

**🎙️ Start transcribing with AI-powered accuracy!** ⚡