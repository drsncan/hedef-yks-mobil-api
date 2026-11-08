from pydantic import BaseModel
from typing import Optional
from datetime import datetime

class ExamCreate(BaseModel):
    exam_type: str
    publisher: Optional[str] = None
    turkish_net: float = 0.0
    math_net: float = 0.0
    social_net: float = 0.0
    science_net: float = 0.0

class ExamResponse(BaseModel):
    id: int
    user_id: int
    exam_type: str
    publisher: Optional[str]
    turkish_net: float
    math_net: float
    social_net: float
    science_net: float
    total_net: float
    exam_date: datetime

    class Config:
        from_attributes = True