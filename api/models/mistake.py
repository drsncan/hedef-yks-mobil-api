from datetime import datetime
from sqlalchemy import Column, Integer, String, Text, DateTime, ForeignKey
from sqlalchemy.orm import relationship
from database.connection import Base


class Mistake(Base):
    __tablename__ = "mistakes"

    id = Column(Integer, primary_key=True, index=True)
    user_id = Column(Integer, ForeignKey("users.id"), nullable=False)
    subject = Column(String(60), nullable=False)       # Örn: AYT Matematik
    topic = Column(String(120), nullable=False)        # Örn: Türev
    root_cause = Column(String(60), nullable=False)    # Örn: Bilgi Eksikliği, Dikkat Hatası
    note = Column(Text, nullable=True)                 # Öğrencinin kısa notu
    image_url = Column(String(255), nullable=True)     # Örn: /uploads/mistakes/abc.jpg
    created_at = Column(DateTime, default=datetime.utcnow)

    owner = relationship("User")