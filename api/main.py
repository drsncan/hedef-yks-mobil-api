import os
from fastapi import FastAPI
from fastapi.staticfiles import StaticFiles
from database.connection import engine, Base
import models.user
import models.exam
import models.study
import models.mistake
import models.curriculum
from routers import auth, exam, study, mistake, curriculum

Base.metadata.create_all(bind=engine)

app = FastAPI(title="Hedef YKS API")

os.makedirs("uploads/mistakes", exist_ok=True)
app.mount("/uploads", StaticFiles(directory="uploads"), name="uploads")

app.include_router(auth.router)
app.include_router(exam.router)
app.include_router(study.router)
app.include_router(mistake.router)
app.include_router(curriculum.router)

@app.get("/")
def root():
    return {"status": "ok", "message": "Hedef YKS API Calisiyor"}