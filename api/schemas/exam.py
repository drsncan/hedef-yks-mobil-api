from datetime import datetime
from typing import Literal
from pydantic import BaseModel, Field, model_validator

SUBJECT_LIMITS = {
    "TYT": {
        "Türkçe": 40,
        "Sosyal Bilimler": 20,
        "Matematik": 40,
        "Fen Bilimleri": 20,
    },
    "AYT": {
        "Matematik": 40,
        "Fizik": 14,
        "Kimya": 13,
        "Biyoloji": 13,
    },
}


class ExamSubjectCreate(BaseModel):
    subject_name: str = Field(..., min_length=2, max_length=50)
    correct_count: int = Field(..., ge=0)
    wrong_count: int = Field(..., ge=0)


class ExamCreate(BaseModel):
    exam_name: str = Field(..., min_length=2, max_length=120)
    exam_type: Literal["TYT", "AYT"]
    subjects: list[ExamSubjectCreate] = Field(..., min_length=1)

    @model_validator(mode="after")
    def validate_subjects(self):
        allowed_limits = SUBJECT_LIMITS[self.exam_type]
        seen = set()

        for item in self.subjects:
            if item.subject_name not in allowed_limits:
                raise ValueError(
                    f"{self.exam_type} için geçersiz ders: {item.subject_name}"
                )
            if item.subject_name in seen:
                raise ValueError(f"Aynı ders birden fazla girilemez: {item.subject_name}")
            seen.add(item.subject_name)

            max_q = allowed_limits[item.subject_name]
            if item.correct_count + item.wrong_count > max_q:
                raise ValueError(
                    f"{item.subject_name} için doğru ve yanlış toplamı en fazla {max_q} olabilir."
                )
        return self


class ExamSubjectResponse(BaseModel):
    id: int
    subject_name: str
    correct_count: int
    wrong_count: int
    net: float

    class Config:
        from_attributes = True


class ExamResponse(BaseModel):
    id: int
    user_id: int
    exam_name: str
    exam_type: str
    total_net: float
    exam_date: datetime
    subjects: list[ExamSubjectResponse]

    class Config:
        from_attributes = True