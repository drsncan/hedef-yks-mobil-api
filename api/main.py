from fastapi import FastAPI
from database.connection import engine, Base
import models.user
from routers import auth # Yeni yazdığımız auth modülünü ekledik

Base.metadata.create_all(bind=engine)

app = FastAPI(title="Hedef YKS API")

# Auth rotalarını (register/login) sisteme dahil et
app.include_router(auth.router)

@app.get("/")
def root():
    return {"status": "ok", "message": "Hedef YKS API Calisiyor"}