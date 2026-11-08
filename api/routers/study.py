from fastapi import APIRouter, Depends, status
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
        duration_minutes=study_in.duration_minutes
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
    studies = db.query(Study).filter(Study.user_id == current_user.id).all()
    return studies