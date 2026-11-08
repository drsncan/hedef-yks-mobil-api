from datetime import datetime
from sqlalchemy import Column, Integer, String, DateTime, ForeignKey
from sqlalchemy.orm import relationship
from database.connection import Base

class Study(Base):
    __tablename__ = "studies"

    id = Column(Integer, primary_key=True, index=True)
    user_id = Column(Integer, ForeignKey("users.id"), nullable=False)
    subject = Column(String(100), nullable=False) # Örn: Matematik, Fizik
    duration_minutes = Column(Integer, nullable=False) # Örn: 45 (dakika)
    study_date = Column(DateTime, default=datetime.utcnow)

    # Kullanıcı tablosu ile ilişki
    owner = relationship("User")