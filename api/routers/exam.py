from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.orm import Session
from database.connection import get_db
from models.exam import Exam
from models.user import User
from schemas.exam import ExamCreate, ExamResponse
from core.deps import get_current_user

router = APIRouter(prefix="/exams", tags=["Exams"])

@router.post("/", response_model=ExamResponse, status_code=status.HTTP_201_CREATED)
def create_exam(
    exam_in: ExamCreate,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user) # SADECE GİRİŞ YAPANLAR EKLER
):
    total = exam_in.turkish_net + exam_in.math_net + exam_in.social_net + exam_in.science_net

    new_exam = Exam(
        user_id=current_user.id,
        exam_type=exam_in.exam_type,
        publisher=exam_in.publisher,
        turkish_net=exam_in.turkish_net,
        math_net=exam_in.math_net,
        social_net=exam_in.social_net,
        science_net=exam_in.science_net,
        total_net=total
    )
    db.add(new_exam)
    db.commit()
    db.refresh(new_exam)
    return new_exam

@router.get("/", response_model=list[ExamResponse])
def get_my_exams(
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    # Sadece giriş yapan kullanıcının sınavlarını getir
    exams = db.query(Exam).filter(Exam.user_id == current_user.id).all()
    return exams