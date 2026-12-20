from datetime import datetime
from typing import Literal
from pydantic import BaseModel, Field


class CurriculumCreate(BaseModel):
    exam_type: Literal["TYT", "AYT"]
    subject_name: str = Field(..., min_length=2, max_length=60)
    topic_name: str = Field(..., min_length=2, max_length=150)


class CurriculumResponse(BaseModel):
    id: int
    exam_type: str
    subject_name: str
    topic_name: str
    created_at: datetime

    class Config:
        from_attributes = True