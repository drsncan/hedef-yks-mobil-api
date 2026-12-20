from datetime import datetime
from sqlalchemy import Column, Integer, String, DateTime
from database.connection import Base


class CurriculumTopic(Base):
    __tablename__ = "curriculum_topics"

    id = Column(Integer, primary_key=True, index=True)
    exam_type = Column(String(10), nullable=False)     # "TYT" veya "AYT"
    subject_name = Column(String(60), nullable=False)  # Örn: Matematik, Fizik
    topic_name = Column(String(150), nullable=False)   # Örn: Fonksiyonlar, İntegral
    created_at = Column(DateTime, default=datetime.utcnow)