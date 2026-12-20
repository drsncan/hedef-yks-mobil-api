import os
import uuid
import shutil
from typing import Optional
from fastapi import APIRouter, Depends, File, Form, HTTPException, Query, UploadFile, status
from sqlalchemy.orm import Session
from database.connection import get_db
from models.mistake import Mistake
from models.user import User
from schemas.mistake import MistakeResponse
from core.deps import get_current_user

router = APIRouter(prefix="/mistakes", tags=["Mistakes (Kara Kutu)"])

UPLOAD_DIR = os.path.join("uploads", "mistakes")
ALLOWED_EXTENSIONS = {".jpg", ".jpeg", ".png", ".webp"}


@router.post("/", response_model=MistakeResponse, status_code=status.HTTP_201_CREATED)
def create_mistake(
    subject: str = Form(...),
    topic: str = Form(...),
    root_cause: str = Form(...),
    note: Optional[str] = Form(default=None),
    image: Optional[UploadFile] = File(default=None),
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    image_url = None

    if image and image.filename:
        ext = os.path.splitext(image.filename)[1].lower()
        if ext not in ALLOWED_EXTENSIONS:
            raise HTTPException(
                status_code=400,
                detail="Sadece .jpg, .jpeg, .png veya .webp formatları desteklenir.",
            )
        os.makedirs(UPLOAD_DIR, exist_ok=True)
        filename = f"{uuid.uuid4().hex}{ext}"
        file_path = os.path.join(UPLOAD_DIR, filename)

        with open(file_path, "wb") as buffer:
            shutil.copyfileobj(image.file, buffer)

        image_url = f"/uploads/mistakes/{filename}"

    new_mistake = Mistake(
        user_id=current_user.id,
        subject=subject.strip(),
        topic=topic.strip(),
        root_cause=root_cause.strip(),
        note=note.strip() if note else None,
        image_url=image_url,
    )
    db.add(new_mistake)
    db.commit()
    db.refresh(new_mistake)
    return new_mistake


@router.get("/", response_model=list[MistakeResponse])
def get_my_mistakes(
    root_cause: Optional[str] = Query(default=None),
    subject: Optional[str] = Query(default=None),
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    query = db.query(Mistake).filter(Mistake.user_id == current_user.id)
    if root_cause:
        query = query.filter(Mistake.root_cause == root_cause)
    if subject:
        query = query.filter(Mistake.subject == subject)
    return query.order_by(Mistake.created_at.desc()).all()


@router.delete("/{mistake_id}", status_code=status.HTTP_204_NO_CONTENT)
def delete_mistake(
    mistake_id: int,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    mistake = (
        db.query(Mistake)
        .filter(Mistake.id == mistake_id, Mistake.user_id == current_user.id)
        .first()
    )
    if not mistake:
        raise HTTPException(status_code=404, detail="Hata kaydı bulunamadı.")

    if mistake.image_url:
        disk_path = mistake.image_url.lstrip("/")
        if os.path.exists(disk_path):
            os.remove(disk_path)

    db.delete(mistake)
    db.commit()
    return None