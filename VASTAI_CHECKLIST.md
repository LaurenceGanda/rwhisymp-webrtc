# ✅ Vast.ai Deployment Checklist

## 🚀 Quick Deploy (Copy & Paste)

### 1. Rent Vast.ai Instance
```
Recommended: RTX 3090/4090, 16GB+ RAM, 50GB+ Storage
Image: pytorch/pytorch:2.0.1-cuda11.7-cudnn8-devel
```

### 2. Upload & Deploy
```bash
# From your local machine:
scp -r whisper_webrtc_backup/ root@YOUR_INSTANCE_IP:~/

# SSH and deploy:
ssh root@YOUR_INSTANCE_IP
cd whisper_webrtc_backup/
./deploy-vastai.sh deploy
```

### 3. Access Your App
```
🌐 Main App: http://YOUR_INSTANCE_IP
🌐 Alt Port: http://YOUR_INSTANCE_IP:8080
🌐 Backend:  http://YOUR_INSTANCE_IP:5000
```

## 🎛️ Deployment Options

```bash
# Basic deployment
./deploy-vastai.sh deploy

# With Jupyter notebook  
./deploy-vastai.sh deploy --jupyter

# Faster model for real-time
./deploy-vastai.sh deploy --model=base --memory=4G

# High accuracy setup
./deploy-vastai.sh deploy --model=large --memory=12G
```

## 📊 Management Commands

```bash
./deploy-vastai.sh status    # Check status & URLs
./deploy-vastai.sh logs      # View logs
./deploy-vastai.sh stop      # Stop services  
./deploy-vastai.sh clean     # Full cleanup
```

## ⚡ Performance Tips

- **RTX 3090/4090**: Best price/performance
- **Base model**: Good balance for most use cases  
- **Medium model**: Default, high quality
- **Large model**: Best accuracy, needs more VRAM

## 💰 Cost Optimization

- Use `base` model for ~$0.20/hr
- Use `medium` model for ~$0.40/hr  
- Use `large` model for ~$0.80/hr
- Auto-shutdown after inactivity to save costs

## 🔧 Troubleshooting

1. **GPU not detected**: Check NVIDIA Docker runtime
2. **Connection refused**: Verify ports 80, 5000, 8080
3. **Out of memory**: Use smaller model or increase instance RAM
4. **Slow transcription**: Check GPU utilization with `nvidia-smi`

---

**🎙️ Ready to transcribe on Vast.ai!** ⚡