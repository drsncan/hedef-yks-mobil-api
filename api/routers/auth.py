from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.orm import Session
from database.connection import get_db
from models.user import User
from schemas.user import UserRegisterRequest, UserLoginRequest, TokenResponse, UserResponse
from core.security import get_password_hash, verify_password, create_access_token
from core.deps import get_current_user
from fastapi.security import OAuth2PasswordRequestForm
router = APIRouter(prefix="/auth", tags=["Authentication"])

@router.post("/register", response_model=UserResponse, status_code=status.HTTP_201_CREATED)
def register(user_in: UserRegisterRequest, db: Session = Depends(get_db)):
    # Sistemde aynı e-posta var mı kontrolü
    existing_user = db.query(User).filter(User.email == user_in.email).first()
    if existing_user:
        raise HTTPException(status_code=400, detail="Bu e-posta adresi zaten kayitli.")

    # Yeni kullanıcı oluştur ve şifreyi hash'le
    new_user = User(
        full_name=user_in.full_name,
        email=user_in.email,
        password_hash=get_password_hash(user_in.password),
        role=user_in.role,
        target_rank=user_in.target_rank
    )
    db.add(new_user)
    db.commit()
    db.refresh(new_user)
    return new_user

@router.post("/login", response_model=TokenResponse)
def login(form_data: OAuth2PasswordRequestForm = Depends(), db: Session = Depends(get_db)):
    # Swagger form_data içinde email'i 'username' alanında gönderir
    user = db.query(User).filter(User.email == form_data.username).first()

    if not user or not verify_password(form_data.password, user.password_hash):
        raise HTTPException(status_code=401, detail="Gecersiz e-posta veya sifre.")

    # Giriş başarılıysa JWT Token üret
    token_payload = {
        "sub": str(user.id),
        "email": user.email,
        "role": user.role.value
    }
    token = create_access_token(data=token_payload)

    return TokenResponse(
        access_token=token,
        token_type="bearer",
        role=user.role.value,
        full_name=user.full_name
    )

@router.get("/me", response_model=UserResponse)
def get_my_profile(current_user: User = Depends(get_current_user)):
    # Bu fonksiyona sadece geçerli bir JWT gönderenler girebilir.
    # Doğrulama başarılıysa sistem kullanıcıyı otomatik olarak current_user değişkenine atar.
    return current_user