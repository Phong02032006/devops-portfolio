"""Notes API: một REST API nhỏ để minh hoạ pipeline DevOps."""
import os
from fastapi import FastAPI, HTTPException
from pydantic import BaseModel
from prometheus_fastapi_instrumentator import Instrumentator

app = FastAPI(title="Notes API", version=os.getenv("APP_VERSION", "dev"))
Instrumentator().instrument(app).expose(app)  # tạo endpoint /metrics cho Prometheus

_notes: dict[int, str] = {}


class Note(BaseModel):
    text: str


@app.get("/health")
def health():
    return {"status": "ok", "version": app.version}


@app.get("/notes")
def list_notes():
    return [{"id": i, "text": t} for i, t in _notes.items()]


@app.post("/notes", status_code=201)
def create_note(note: Note):
    note_id = max(_notes, default=0) + 1
    _notes[note_id] = note.text
    return {"id": note_id, "text": note.text}


@app.delete("/notes/{note_id}", status_code=204)
def delete_note(note_id: int):
    if _notes.pop(note_id, None) is None:
        raise HTTPException(status_code=404, detail="Note not found")
