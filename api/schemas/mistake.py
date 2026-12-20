from datetime import datetime
from typing import Optional
from pydantic import BaseModel


class MistakeResponse(BaseModel):
    id: int
    user_id: int
    subject: str
    topic: str
    root_cause: str
    note: Optional[str] = None
    image_url: Optional[str] = None
    created_at: datetime

    class Config:
        from_attributes = True