from datetime import datetime
from sqlalchemy import Column, Integer, String, Float, DateTime, ForeignKey
from sqlalchemy.orm import relationship
from database.connection import Base


class Exam(Base):
    __tablename__ = "exams"

    id = Column(Integer, primary_key=True, index=True)
    user_id = Column(Integer, ForeignKey("users.id"), nullable=False)
    exam_name = Column(String(120), nullable=False)        # Örn: 3D TYT-1
    exam_type = Column(String(10), nullable=False)         # "TYT" veya "AYT"
    total_net = Column(Float, default=0.0, nullable=False) # Tüm derslerin toplam neti
    exam_date = Column(DateTime, default=datetime.utcnow)

    owner = relationship("User")
    subjects = relationship(
        "ExamSubject",
        back_populates="exam",
        cascade="all, delete-orphan",
    )


class ExamSubject(Base):
    __tablename__ = "exam_subjects"

    id = Column(Integer, primary_key=True, index=True)
    exam_id = Column(Integer, ForeignKey("exams.id", ondelete="CASCADE"), nullable=False)
    subject_name = Column(String(50), nullable=False)      # Örn: Türkçe, Matematik, Fizik
    correct_count = Column(Integer, nullable=False)
    wrong_count = Column(Integer, nullable=False)
    net = Column(Float, nullable=False)                    # 4Y 1D kuralıyla ders neti

    exam = relationship("Exam", back_populates="subjects")