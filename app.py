



from fastapi import FastAPI, UploadFile, File
import os
import uuid
import librosa
from transformers import pipeline


app = FastAPI()

MODEL_ID = "Speech-Arena-2025/DF_Arena_1B_V_1"

print("Loading DF-Arena...")
detector = pipeline(
    "antispoofing",
    model=MODEL_ID,
    trust_remote_code=True,
    device=-1
)
print("DF-Arena loaded!")

UPLOAD_DIR = "uploaded_audio"
os.makedirs(UPLOAD_DIR, exist_ok=True)


@app.get("/")
def home():
    return {"message": "Voice Detection API is running"}


@app.post("/detect")
async def detect_voice(file: UploadFile = File(...)):

    # Generate a unique filename
    filename = f"{uuid.uuid4()}_{file.filename}"
    filepath = os.path.join(UPLOAD_DIR, filename)

    # Save uploaded audio
    with open(filepath, "wb") as audio:
        audio.write(await file.read())

    # Load audio and convert to 16 kHz mono
    audio_data, sample_rate = librosa.load(filepath, sr=16000, mono=True)

    # Run DF-Arena
    result = detector(audio_data)

    # Extract prediction and scores 
    prediction = result["label"]
    scores = result["all_scores"]

    return {
        "filename": filename,
        "prediction": prediction,
        "spoof_score": scores["spoof"],
        "bonafide_score": scores["bonafide"]
    }























