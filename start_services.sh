#!/bin/bash

# Whisper WebRTC Integration Setup Script
# This script helps start both the frontend and backend services

echo "🚀 Whisper WebRTC Integration Setup"
echo "======================================"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Check if running in the correct directory
if [ ! -d "rwhisymp-backend" ] || [ ! -d "rwhisymp-frontend" ]; then
    echo -e "${RED}❌ Error: Please run this script from the whisper_webrtc_backup directory${NC}"
    echo "Expected directory structure:"
    echo "  - rwhisymp-backend/"
    echo "  - rwhisymp-frontend/"
    exit 1
fi

echo -e "${YELLOW}📋 Setup Instructions:${NC}"
echo ""
echo "1. BACKEND (Terminal 1):"
echo "   cd rwhisymp-backend"
echo "   # Install Python dependencies:"
echo "   pip install -r requirements.txt"
echo "   # Start the backend:"
echo "   python app.py"
echo ""
echo "2. FRONTEND (Terminal 2):"
echo "   cd rwhisymp-frontend"
echo "   # Install Node.js dependencies (choose one):"
echo "   npm install  # or"
echo "   yarn install # or"
echo "   bun install"
echo "   # Start the frontend:"
echo "   npm run dev  # or"
echo "   yarn dev     # or"
echo "   bun dev"
echo ""
echo -e "${GREEN}🌐 Service URLs:${NC}"
echo "  - Backend (Whisper API): http://localhost:5000"
echo "  - Frontend (React App):  http://localhost:8080"
echo ""
echo -e "${YELLOW}💡 Integration Features:${NC}"
echo "  ✅ OpenAI Whisper for accurate transcription"
echo "  ✅ Socket.IO for real-time audio streaming"
echo "  ✅ Professional React UI with audio visualization"
echo "  ✅ WebM audio format with MediaRecorder API"
echo "  ✅ Connection status monitoring"
echo "  ✅ Noise suppression and processing options"
echo ""
echo -e "${GREEN}🎯 Ready to start! Open two terminals and follow the instructions above.${NC}"