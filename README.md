# Hedef YKS - Mobil Uygulama ve Web API

Bu proje, Ankara Üniversitesi BLM4587 dersi kapsamında geliştirilen YKS Sayısal hazırlık asistanıdır.

## Proje Yapısı
- `/api`: FastAPI (Python) tabanlı Web API servisi ve veritabanı uç noktaları.
- `/mobile`: Flutter & Dart ile geliştirilmiş çapraz platform mobil uygulama.

## Kurulum ve Çalıştırma

### 1. Web API
```bash
cd api
python -m venv venv
# Windows:
.\venv\Scripts\activate
pip install -r requirements.txt
uvicorn main:app --reload --port 8000