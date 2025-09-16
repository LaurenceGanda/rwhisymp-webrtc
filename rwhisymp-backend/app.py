import os
import subprocess
import whisper
import torch
from flask import Flask, render_template_string
from flask_socketio import SocketIO, emit

# --- App and Model Setup ---
app = Flask(__name__)
app.config['SECRET_KEY'] = 'secret!'
socketio = SocketIO(app, async_mode='threading', cors_allowed_origins="*")

DEVICE = "cuda" if torch.cuda.is_available() else "cpu"
MODEL_NAME = "medium.en"
print(f"Loading Whisper model '{MODEL_NAME}' on device '{DEVICE}'...")
model = whisper.load_model(MODEL_NAME, device=DEVICE)
print("Model loaded successfully.")

# We need a buffer to accumulate audio chunks
audio_buffer = []

# --- HTML Template (with one small JS change) ---
HTML_TEMPLATE = """
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Whisper Real-Time Transcription</title>
    <style>
        body { font-family: sans-serif; background-color: #1a1a1a; color: #e0e0e0; display: flex; flex-direction: column; align-items: center; justify-content: center; height: 100vh; margin: 0; }
        h1 { color: #4CAF50; }
        button { background-color: #4CAF50; color: white; padding: 15px 25px; font-size: 18px; border: none; border-radius: 5px; cursor: pointer; margin: 20px; transition: background-color 0.3s; }
        button:hover { background-color: #45a049; }
        button#stopButton { background-color: #f44336; }
        button#stopButton:hover { background-color: #da190b; }
        #transcription { width: 80%; max-width: 800px; height: 200px; background-color: #333; border: 1px solid #555; border-radius: 5px; padding: 15px; overflow-y: scroll; font-size: 16px; line-height: 1.5; color: #f0f0f0; }
        #status { margin-top: 20px; font-style: italic; color: #aaa; }
    </style>
</head>
<body>
    <h1>Whisper Real-Time Transcription</h1>
    <button id="startButton">Start Recording</button>
    <button id="stopButton" disabled>Stop Recording</button>
    <div id="transcription"></div>
    <div id="status">Status: Not Connected</div>

    <script src="https://cdnjs.cloudflare.com/ajax/libs/socket.io/4.7.2/socket.io.min.js"></script>
    <script>
        document.addEventListener('DOMContentLoaded', (event) => {
            const socket = io();
            const startButton = document.getElementById('startButton');
            const stopButton = document.getElementById('stopButton');
            const transcriptionDiv = document.getElementById('transcription');
            const statusDiv = document.getElementById('status');

            let mediaRecorder;
            let isRecording = false;

            socket.on('connect', () => { statusDiv.textContent = 'Status: Connected'; });
            socket.on('disconnect', () => { statusDiv.textContent = 'Status: Disconnected'; });

            socket.on('transcription_update', (data) => {
                transcriptionDiv.textContent = data.transcription;
                transcriptionDiv.scrollTop = transcriptionDiv.scrollHeight;
            });

            startButton.onclick = () => {
                transcriptionDiv.textContent = '';
                // ** NEW LINE **: Tell the server to clear its buffer
                socket.emit('start_transcription');

                navigator.mediaDevices.getUserMedia({ audio: true })
                    .then(stream => {
                        mediaRecorder = new MediaRecorder(stream);
                        mediaRecorder.ondataavailable = event => {
                            if (event.data.size > 0) socket.emit('audio_chunk', event.data);
                        };
                        mediaRecorder.start(2000); 
                        isRecording = true;
                        startButton.disabled = true;
                        stopButton.disabled = false;
                        statusDiv.textContent = 'Status: Recording...';
                    });
            };

            stopButton.onclick = () => {
                if (mediaRecorder && isRecording) {
                    mediaRecorder.stop();
                    isRecording = false;
                    startButton.disabled = false;
                    stopButton.disabled = true;
                    statusDiv.textContent = 'Status: Connected';
                }
            };
        });
    </script>
</body>
</html>
"""

# --- Server-Side Logic ---
@app.route('/')
def index():
    return render_template_string(HTML_TEMPLATE)

@socketio.on('start_transcription')
def clear_buffer():
    """Clears the audio buffer when the client starts a new recording."""
    global audio_buffer
    audio_buffer = []
    print("Audio buffer cleared.")

@socketio.on('audio_chunk')
def handle_audio_chunk(chunk):
    """Accumulates audio chunks and transcribes them."""
    global audio_buffer
    audio_buffer.append(chunk)
    print(f"Received audio chunk, buffer size is now {len(audio_buffer)} chunks.")
    
    # Write the entire accumulated buffer to a file
    full_audio_data = b''.join(audio_buffer)
    
    temp_webm_path = "temp_audio.webm"
    temp_wav_path = "temp_audio.wav"

    try:
        with open(temp_webm_path, 'wb') as f:
            f.write(full_audio_data)

        # Use ffmpeg to convert the accumulated WebM to WAV
        command = [
            "ffmpeg", "-i", temp_webm_path, "-ar", "16000", "-ac", "1",
            "-c:a", "pcm_s16le", "-y", temp_wav_path
        ]
        subprocess.run(command, check=True, capture_output=True)
        print("Successfully converted accumulated WebM to WAV.")

        # Transcribe the converted WAV file
        result = model.transcribe(temp_wav_path, fp16=torch.cuda.is_available())
        text = result['text'].strip()

        print(f"Transcription result: '{text}'")

        if text:
            emit('transcription_update', {'transcription': text})

    except subprocess.CalledProcessError as e:
        # This can happen if the initial chunks are too small to be valid
        print(f"ffmpeg error (likely ignorable on first chunks): {e.stderr.decode()}")
    except Exception as e:
        print(f"An error occurred: {e}")
    finally:
        # Clean up temporary files
        if os.path.exists(temp_webm_path):
            os.remove(temp_webm_path)
        if os.path.exists(temp_wav_path):
            os.remove(temp_wav_path)

if __name__ == '__main__':
    socketio.run(app, host='0.0.0.0', port=5000, debug=False, allow_unsafe_werkzeug=True)
