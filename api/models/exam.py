from datetime import datetime
from sqlalchemy import Column, Integer, String, Float, DateTime, ForeignKey
from sqlalchemy.orm import relationship
from database.connection import Base

class Exam(Base):
    __tablename__ = "exams"

    id = Column(Integer, primary_key=True, index=True)
    user_id = Column(Integer, ForeignKey("users.id"), nullable=False) # Hangi öğrenciye ait
    exam_type = Column(String(10), nullable=False) # "TYT" veya "AYT"
    publisher = Column(String(100), nullable=True) # Yayın adı (Örn: 3D, Özdebir)

    # TYT Netleri (Örnek)
    turkish_net = Column(Float, default=0.0)
    math_net = Column(Float, default=0.0)
    social_net = Column(Float, default=0.0)
    science_net = Column(Float, default=0.0)

    total_net = Column(Float, default=0.0)
    exam_date = Column(DateTime, default=datetime.utcnow)

    # Kullanıcı tablosu ile ilişki
    owner = relationship("User")