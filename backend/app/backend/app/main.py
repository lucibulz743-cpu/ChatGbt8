
import os
from fastapi import FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel
from google import genai

app = FastAPI(title="CHAT BOT 8")

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=False,
    allow_methods=["*"],
    allow_headers=["*"],
)

API_KEY = os.getenv("GEMINI_API_KEY")
client = genai.Client(api_key=API_KEY) if API_KEY else None

MODEL = "gemini-3.8-flash"

SYSTEM_PROMPT = """
Ești CHAT BOT 8, un asistent AI inteligent.
Răspunzi în limba utilizatorului.
Oferi răspunsuri clare, utile și corecte.
Nu inventezi informații.
Dacă nu știi ceva, spui sincer.
"""

class ChatRequest(BaseModel):
    message: str

@app.get("/")
def home():
    return {"app": "CHAT BOT 8", "status": "online"}

@app.get("/health")
def health():
    return {"status": "ok", "gemini_configured": client is not None}

@app.post("/chat")
def chat(request: ChatRequest):
    if not client:
        raise HTTPException(
            status_code=503,
            detail="Cheia Gemini nu este configurată."
        )

    if not request.message.strip():
        raise HTTPException(status_code=400, detail="Mesaj gol.")

    try:
        response = client.models.generate_content(
            model=MODEL,
            contents=SYSTEM_PROMPT + "\n\nUtilizator: " + request.message
        )
        return {"response": response.text or "Nu am putut genera un răspuns."}
    except Exception:
        raise HTTPException(
            status_code=502,
            detail="Eroare la conectarea cu Gemini."
        )
