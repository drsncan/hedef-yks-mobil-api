from pydantic import BaseModel
from datetime import datetime

class StudyCreate(BaseModel):
    subject: str
    duration_minutes: int
    question_count: int = 0 # YENİ EKLENDİ

class StudyResponse(BaseModel):
    id: int
    user_id: int
    subject: str
    duration_minutes: int
    question_count: int # YENİ EKLENDİ
    study_date: datetime

    class Config:
        from_attributes = True