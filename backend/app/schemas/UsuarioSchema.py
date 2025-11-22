from pydantic import BaseModel, EmailStr, Field
from typing import Optional
from enum import Enum

class TipoUsuarioEnum(str, Enum):
    professor = "professor"
    coordenador = "coordenador"

class UsuarioCreate(BaseModel):
    nome: str
    email: EmailStr
    senha: str
    tipo_usuario: Optional[TipoUsuarioEnum] = TipoUsuarioEnum.professor

class UsuarioRead(BaseModel):
    id: int
    nome: str
    email: EmailStr
    tipo_usuario: TipoUsuarioEnum
    ativo: bool

    class Config:
        from_attributes = True

class UsuarioUpdate(BaseModel):
    nome: Optional[str] = None
    email: Optional[EmailStr] = None
    senha: Optional[str] = None
    tipo_usuario: Optional[TipoUsuarioEnum] = None
    ativo: Optional[bool] = None

class TokenSchema(BaseModel):
    access_token: str
    token_type: str

class UserDataSchema(BaseModel):
    id: int
    nome: str
    email: EmailStr
    tipo_usuario: TipoUsuarioEnum

    class Config:
        from_attributes = True

class LoginResponseSchema(BaseModel):
    access_token: str
    refresh_token: str
    token_type: str
    user: UserDataSchema

class LoginRequestForm(BaseModel):
    email: str = Field(..., example="admin@email.com", description="Email do usuário")
    password: str = Field(..., example="senha123", description="Senha do usuário")

    class Config:
        json_schema_extra = {
            "example": {
                "email": "admin@email.com",
                "password": "senha123",
            }
        }

class RefreshTokenRequest(BaseModel):
    refresh_token: str = Field(..., description="Refresh token para renovar o access token")