from fastapi import FastAPI

app = FastAPI(
    title="Hedef YKS API",
    description="YKS Hazırlık Asistanı Mobil Uygulama Web API Servisi",
    version="1.0.0"
)

@app.get("/")
def root():
    return {"status": "ok", "message": "Hedef YKS API Calisiyor"}

@app.get("/health")
def health_check():
    return {"service": "running", "database": "waiting_configuration"}