from typing import Optional
from pydantic import BaseModel, EmailStr
from models.user import UserRole

# Kullanıcıdan Kayıt Olurken İstenecek Veriler
class UserRegisterRequest(BaseModel):
    full_name: str
    email: EmailStr
    password: str
    target_rank: Optional[int] = 5000
    role: Optional[UserRole] = UserRole.STUDENT

# Kullanıcıdan Giriş Yaparken İstenecek Veriler
class UserLoginRequest(BaseModel):
    email: EmailStr
    password: str

# Başarılı Giriş Sonrası Dönülecek Token Formatı
class TokenResponse(BaseModel):
    access_token: str
    token_type: str = "bearer"
    role: str
    full_name: str

# Kayıt Sonrası Dönülecek Kullanıcı Bilgisi (Şifre hariç)
class UserResponse(BaseModel):
    id: int
    full_name: str
    email: EmailStr
    role: UserRole
    target_rank: Optional[int]

    class Config:
        from_attributes = True