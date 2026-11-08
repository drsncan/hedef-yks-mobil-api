from pydantic_settings import BaseSettings

class Settings(BaseSettings):
    PROJECT_NAME: str = "Hedef YKS API"
    # Eğer PostgreSQL kurarken şifreni farklı yaptıysan "postgres:postgres" kısmındaki ikinci postgres'i değiştir.
    DATABASE_URL: str = "postgresql+psycopg2://postgres:postgres@localhost:5432/hedefyks_db"

    # JWT (Giriş Token) ayarları
    SECRET_KEY: str = "super_gizli_anahtar_hedefyks_2026"
    ALGORITHM: str = "HS256"
    ACCESS_TOKEN_EXPIRE_MINUTES: int = 60 * 24

settings = Settings()