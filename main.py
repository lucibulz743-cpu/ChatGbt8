import os
from typing import Literal

import httpx
from fastapi import FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel, Field

APP_NAME = "CHAT BOT 8"
OLLAMA_URL = os.getenv("OLLAMA_URL", "http://127.0.0.1:11434").rstrip("/")
OLLAMA_MODEL = os.getenv("OLLAMA_MODEL", "qwen2.5:3b")

SYSTEM_PROMPT = """Ești CHAT BOT 8, un asistent AI care răspunde în limba utilizatorului.
Fii clar, respectuos și util. Nu inventa fapte, cifre, citate, surse sau acțiuni.
Dacă nu știi sau nu ești sigur, spune explicit acest lucru.
Separă faptele confirmate de estimări și opinii. Pentru informații importante,
încurajează verificarea în surse oficiale. Nu pretinde că ai acces la internet
sau că ai verificat surse dacă nu ai făcut-o."""

app = FastAPI(title=APP_NAME, version="0.1.0")

# CORS deschis este comod pentru dezvoltare. Restrânge originile înainte de producție.
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=False,
    allow_methods=["GET", "POST"],
    allow_headers=["*"],
)


class Message(BaseModel):
    role: Literal["user", "assistant"] 
    content: str = Field(min_length=1, max_length=12000)


class ChatRequest(BaseModel):
    messages: list[Message] = Field(min_length=1, max_length=40)


class ChatResponse(BaseModel):
    reply: str
    model: str


@app.get("/")
async def root():
    return {"name": APP_NAME, "status": "running", "docs": "/docs"}


@app.get("/health")
async def health():
    return {"status": "ok", "name": APP_NAME, "model": OLLAMA_MODEL}


@app.post("/chat", response_model=ChatResponse)
async def chat(payload: ChatRequest):
    conversation = [{"role": "system", "content": SYSTEM_PROMPT}]
    conversation.extend(m.model_dump() for m in payload.messages)

    try:
        async with httpx.AsyncClient(timeout=httpx.Timeout(120.0)) as client:
            response = await client.post(
                f"{OLLAMA_URL}/api/chat",
                json={
                    "model": OLLAMA_MODEL,
                    "messages": conversation,
                    "stream": False,
                    "options": {"temperature": 0.4},
                },
            )
            response.raise_for_status()
            data = response.json()
    except httpx.ConnectError:
        raise HTTPException(
            status_code=503,
            detail="Nu mă pot conecta la Ollama. Verifică dacă Ollama este pornit pe calculator.",
        )
    except httpx.TimeoutException:
        raise HTTPException(status_code=504, detail="Modelul AI a răspuns prea lent. Încearcă din nou.")
    except httpx.HTTPStatusError as exc:
        detail = "Ollama a returnat o eroare."
        try:
            detail = exc.response.json().get("error", detail)
        except Exception:
            pass
        raise HTTPException(status_code=502, detail=detail)
    except (ValueError, KeyError):
        raise HTTPException(status_code=502, detail="Răspuns invalid primit de la modelul AI.")

    reply = data.get("message", {}).get("content", "").strip()
    if not reply:
        raise HTTPException(status_code=502, detail="Modelul AI nu a returnat un răspuns.")
    return ChatResponse(reply=reply, model=OLLAMA_MODEL)
