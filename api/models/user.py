import enum
from datetime import datetime
from sqlalchemy import Column, Integer, String, Enum, DateTime
from database.connection import Base

class UserRole(str, enum.Enum):
    ADMIN = "admin"
    STUDENT = "student"

class User(Base):
    __tablename__ = "users"

    id = Column(Integer, primary_key=True, index=True)
    full_name = Column(String(100), nullable=False)
    email = Column(String(255), unique=True, index=True, nullable=False)
    password_hash = Column(String(255), nullable=False)
    role = Column(Enum(UserRole), default=UserRole.STUDENT, nullable=False)
    target_rank = Column(Integer, nullable=True)
    created_at = Column(DateTime, default=datetime.utcnow)