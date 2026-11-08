from fastapi import FastAPI
from database.connection import engine, Base
import models.user
import models.exam # YENİ EKLENDİ
import models.study
from routers import auth
from routers import exam # YENİ EKLENDİ
from routers import study
Base.metadata.create_all(bind=engine)

app = FastAPI(title="Hedef YKS API")

app.include_router(auth.router)
app.include_router(exam.router) # YENİ EKLENDİ
app.include_router(study.router)

@app.get("/")
def root():
    return {"status": "ok", "message": "Hedef YKS API Calisiyor"}