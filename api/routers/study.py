from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.orm import Session
from database.connection import get_db
from models.study import Study
from models.user import User
from schemas.study import StudyCreate, StudyResponse
from core.deps import get_current_user

router = APIRouter(prefix="/studies", tags=["Studies"])

@router.post("/", response_model=StudyResponse, status_code=status.HTTP_201_CREATED)
def create_study(
    study_in: StudyCreate,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    new_study = Study(
        user_id=current_user.id,
        subject=study_in.subject,
        duration_minutes=study_in.duration_minutes,
        question_count=study_in.question_count
    )
    db.add(new_study)
    db.commit()
    db.refresh(new_study)
    return new_study

@router.get("/", response_model=list[StudyResponse])
def get_my_studies(
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    # En son eklenen en üstte görünsün diye tarihe göre tersten sıralıyoruz
    studies = db.query(Study).filter(Study.user_id == current_user.id).order_by(Study.study_date.desc()).all()
    return studies

@router.delete("/{study_id}", status_code=status.HTTP_204_NO_CONTENT)
def delete_study(
    study_id: int,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    study = db.query(Study).filter(Study.id == study_id, Study.user_id == current_user.id).first()
    if not study:
        raise HTTPException(status_code=404, detail="Calisma kaydi bulunamadi.")

    db.delete(study)
    db.commit()
    return None

@router.put("/{study_id}", response_model=StudyResponse)
def update_study(
    study_id: int,
    study_in: StudyCreate,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    study = db.query(Study).filter(Study.id == study_id, Study.user_id == current_user.id).first()
    if not study:
        raise HTTPException(status_code=404, detail="Calisma kaydi bulunamadi.")

    study.subject = study_in.subject
    study.duration_minutes = study_in.duration_minutes
    study.question_count = study_in.question_count

    db.commit()
    db.refresh(study)
    return study