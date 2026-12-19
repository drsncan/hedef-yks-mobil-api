from typing import Optional
from fastapi import APIRouter, Depends, HTTPException, Query, status
from sqlalchemy.orm import Session
from database.connection import get_db
from models.exam import Exam, ExamSubject
from models.user import User
from schemas.exam import ExamCreate, ExamResponse
from core.deps import get_current_user

router = APIRouter(prefix="/exams", tags=["Exams"])


def calculate_net(correct: int, wrong: int) -> float:
    return round(correct - (wrong / 4.0), 2)


@router.post("/", response_model=ExamResponse, status_code=status.HTTP_201_CREATED)
def create_exam(
    exam_in: ExamCreate,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    subject_models = []
    total_net = 0.0

    for item in exam_in.subjects:
        net = calculate_net(item.correct_count, item.wrong_count)
        total_net += net
        subject_models.append(
            ExamSubject(
                subject_name=item.subject_name,
                correct_count=item.correct_count,
                wrong_count=item.wrong_count,
                net=net,
            )
        )

    new_exam = Exam(
        user_id=current_user.id,
        exam_name=exam_in.exam_name.strip(),
        exam_type=exam_in.exam_type,
        total_net=round(total_net, 2),
        subjects=subject_models,
    )
    db.add(new_exam)
    db.commit()
    db.refresh(new_exam)
    return new_exam


@router.get("/", response_model=list[ExamResponse])
def get_my_exams(
    exam_type: Optional[str] = Query(default=None, pattern="^(TYT|AYT)$"),
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    query = db.query(Exam).filter(Exam.user_id == current_user.id)
    if exam_type:
        query = query.filter(Exam.exam_type == exam_type)
    return query.order_by(Exam.exam_date.desc()).all()


@router.put("/{exam_id}", response_model=ExamResponse)
def update_exam(
    exam_id: int,
    exam_in: ExamCreate,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    exam = db.query(Exam).filter(Exam.id == exam_id, Exam.user_id == current_user.id).first()
    if not exam:
        raise HTTPException(status_code=404, detail="Deneme kaydi bulunamadi.")

    exam.exam_name = exam_in.exam_name.strip()
    exam.exam_type = exam_in.exam_type
    exam.subjects.clear()
    db.flush()

    total_net = 0.0
    for item in exam_in.subjects:
        net = calculate_net(item.correct_count, item.wrong_count)
        total_net += net
        exam.subjects.append(
            ExamSubject(
                subject_name=item.subject_name,
                correct_count=item.correct_count,
                wrong_count=item.wrong_count,
                net=net,
            )
        )

    exam.total_net = round(total_net, 2)
    db.commit()
    db.refresh(exam)
    return exam


@router.delete("/{exam_id}", status_code=status.HTTP_204_NO_CONTENT)
def delete_exam(
    exam_id: int,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    exam = db.query(Exam).filter(Exam.id == exam_id, Exam.user_id == current_user.id).first()
    if not exam:
        raise HTTPException(status_code=404, detail="Deneme kaydi bulunamadi.")

    db.delete(exam)
    db.commit()
    return None