# Whisper WebRTC Integration

A complete speech-to-text application combining OpenAI Whisper AI with a professional React frontend, connected via Socket.IO for real-time audio streaming.

## Architecture Overview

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

## Features

### Frontend (React + TypeScript)
- ✅ **Professional UI**: Modern glassmorphism design with shadcn/ui components
- ✅ **Real-time Audio Visualization**: Canvas-based frequency analysis
- ✅ **Socket.IO Integration**: WebSocket communication with backend
- ✅ **MediaRecorder API**: WebM audio capture and streaming
- ✅ **Connection Monitoring**: Live backend connection status
- ✅ **Export Functionality**: Download transcriptions as text files
- ✅ **Responsive Design**: Mobile-first with dark/light themes
- ✅ **Processing Options**: Noise suppression toggles

### Backend (Python + Flask)
- ✅ **OpenAI Whisper**: State-of-the-art speech recognition
- ✅ **Socket.IO Server**: Real-time WebSocket communication
- ✅ **GPU Acceleration**: CUDA support with CPU fallback
- ✅ **Audio Processing**: FFmpeg WebM-to-WAV conversion
- ✅ **Docker Support**: CUDA-enabled containerization
- ✅ **CORS Enabled**: Cross-origin requests for frontend

## Quick Start

### Prerequisites
- **Backend**: Python 3.8+, PyTorch, FFmpeg
- **Frontend**: Node.js 18+ (or Bun/Yarn)
- **Hardware**: CUDA GPU recommended (optional)

### Installation

1. **Run the setup script**:
```bash
./start_services.sh
```

2. **Or manually start services**:

**Terminal 1 - Backend**:
```bash
cd rwhisymp-backend
pip install -r requirements.txt
python app.py
```

**Terminal 2 - Frontend**:
```bash
cd rwhisymp-frontend
npm install
npm run dev
```

### Access Points
- **Frontend**: http://localhost:8080 (React App)
- **Backend**: http://localhost:5000 (API + Original HTML)

## Integration Details

### Audio Flow
1. **Frontend** captures audio using `MediaRecorder` (WebM format)
2. **Audio chunks** are sent via Socket.IO to backend every 1 second
3. **Backend** accumulates chunks and processes with Whisper
4. **Transcriptions** are sent back to frontend in real-time
5. **Frontend** displays results with professional UI

### Socket.IO Events

#### Client → Server
- `start_transcription`: Initialize new transcription session
- `audio_chunk`: Send WebM audio data blob

#### Server → Client  
- `transcription_update`: Send transcription results
- `connect`/`disconnect`: Connection status changes

### Key Files

#### Frontend Integration
- `src/services/whisperSocket.ts`: Socket.IO service wrapper
- `src/components/SpeechRecognitionApp.tsx`: Main app with MediaRecorder
- `src/components/AudioVisualizer.tsx`: Real-time audio visualization
- `src/components/TranscriptionDisplay.tsx`: Professional results display

#### Backend Integration
- `app.py`: Flask+Socket.IO server with CORS enabled
- Port changed from 8080 → 5000 to avoid frontend conflict

## Technical Improvements

### From Original Architecture
1. **Unified Communication**: Socket.IO replaces separate implementations
2. **Better Audio Quality**: Whisper AI vs browser Web Speech API
3. **Real-time Streaming**: Continuous audio chunks vs batch processing
4. **Professional UI**: Complete React app vs embedded HTML
5. **Cross-platform**: Works offline vs requiring internet connection
6. **GPU Acceleration**: Hardware acceleration for faster processing

### Configuration Options
```typescript
// Frontend audio settings
const stream = await navigator.mediaDevices.getUserMedia({ 
  audio: {
    echoCancellation: true,
    noiseSuppression: true,
    autoGainControl: true,
    sampleRate: 16000
  } 
});

// MediaRecorder settings
const mediaRecorder = new MediaRecorder(stream, {
  mimeType: 'audio/webm;codecs=opus'
});
```

## Troubleshooting

### Common Issues

1. **"Backend not connected"**
   - Ensure backend is running on port 5000
   - Check browser console for Socket.IO errors
   - Verify CORS is enabled in backend

2. **"MediaRecorder not supported"**
   - Use modern browser (Chrome, Firefox, Safari 14+)
   - Ensure HTTPS for microphone access (or localhost)

3. **Poor transcription quality**
   - Check microphone permissions
   - Reduce background noise
   - Speak clearly and at normal pace
   - Consider upgrading to larger Whisper model

4. **Installation issues**
   - Install PyTorch with CUDA if available
   - Ensure FFmpeg is installed system-wide
   - Use Python virtual environment

## Performance Optimization

### Backend
- **Model size**: Switch between `tiny`, `base`, `small`, `medium`, `large`
- **GPU memory**: Monitor VRAM usage with larger models
- **Audio chunks**: Adjust recording interval (500ms - 2000ms)

### Frontend
- **Bundle size**: Tree-shaking removes unused Radix UI components
- **Audio visualization**: Optimized Canvas rendering with RAF
- **State management**: Efficient React hooks without external state library

## Security Considerations

- **CORS**: Currently allows all origins (`*`) - restrict in production
- **Audio data**: Transmitted over WebSocket, ensure HTTPS in production  
- **File uploads**: No persistent storage - audio is processed in memory
- **Dependencies**: Regularly update packages for security patches

## License

This integration maintains compatibility with original project licensing while adding the Socket.IO communication layer and enhanced React frontend.