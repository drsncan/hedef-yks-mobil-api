from typing import Optional
from fastapi import APIRouter, Depends, HTTPException, Query, status
from sqlalchemy.orm import Session
from database.connection import get_db
from models.curriculum import CurriculumTopic
from models.user import User
from schemas.curriculum import CurriculumCreate, CurriculumResponse
from core.deps import get_current_user, get_current_admin

router = APIRouter(prefix="/curriculum", tags=["Curriculum (Müfredat)"])


@router.get("/", response_model=list[CurriculumResponse])
def list_topics(
    exam_type: Optional[str] = Query(default=None, pattern="^(TYT|AYT)$"),
    subject_name: Optional[str] = Query(default=None),
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    query = db.query(CurriculumTopic)
    if exam_type:
        query = query.filter(CurriculumTopic.exam_type == exam_type)
    if subject_name:
        query = query.filter(CurriculumTopic.subject_name == subject_name)
    return query.order_by(CurriculumTopic.exam_type, CurriculumTopic.subject_name, CurriculumTopic.id).all()


@router.post("/", response_model=CurriculumResponse, status_code=status.HTTP_201_CREATED)
def create_topic(
    topic_in: CurriculumCreate,
    db: Session = Depends(get_db),
    admin_user: User = Depends(get_current_admin),
):
    new_topic = CurriculumTopic(
        exam_type=topic_in.exam_type,
        subject_name=topic_in.subject_name.strip(),
        topic_name=topic_in.topic_name.strip(),
    )
    db.add(new_topic)
    db.commit()
    db.refresh(new_topic)
    return new_topic


@router.put("/{topic_id}", response_model=CurriculumResponse)
def update_topic(
    topic_id: int,
    topic_in: CurriculumCreate,
    db: Session = Depends(get_db),
    admin_user: User = Depends(get_current_admin),
):
    topic = db.query(CurriculumTopic).filter(CurriculumTopic.id == topic_id).first()
    if not topic:
        raise HTTPException(status_code=404, detail="Kazanım/konu bulunamadı.")

    topic.exam_type = topic_in.exam_type
    topic.subject_name = topic_in.subject_name.strip()
    topic.topic_name = topic_in.topic_name.strip()

    db.commit()
    db.refresh(topic)
    return topic


@router.delete("/{topic_id}", status_code=status.HTTP_204_NO_CONTENT)
def delete_topic(
    topic_id: int,
    db: Session = Depends(get_db),
    admin_user: User = Depends(get_current_admin),
):
    topic = db.query(CurriculumTopic).filter(CurriculumTopic.id == topic_id).first()
    if not topic:
        raise HTTPException(status_code=404, detail="Kazanım/konu bulunamadı.")

    db.delete(topic)
    db.commit()
    return None