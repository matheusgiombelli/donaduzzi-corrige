from pydantic import BaseModel
from typing import Optional

class AlternativaCreate(BaseModel):
    texto: str

class AlternativaResponse(BaseModel):
    id: int
    texto: str

    class Config:
        from_attributes = True

class AlternativaUpdate(BaseModel):
    texto: Optional[str] = None