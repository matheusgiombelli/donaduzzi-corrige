from fastapi import APIRouter, HTTPException, status, Depends
from typing import Optional

from app.database import db_dependency
from app.login import get_current_user
from app.models.UsuarioModel import Usuario
from app.schemas.ProvaSchema import (
    ProvaCreate,
    ProvaResponse,
    ProvaUpdate,
    QuestaoProvaCreate,
    QuestaoProvaUpdate,
    ProvaCalculoResponse,
    QuestaoCalculoResponse
)
from app.services.ProvaService import ProvaService
from app.services.NotaService import NotaService

router = APIRouter(prefix="/provas", tags=["Provas"])


@router.get("/", response_model=list[ProvaResponse])
async def list_provas(
    db: db_dependency,
    current_user: Usuario = Depends(get_current_user),
    turma_id: Optional[int] = None,
    grupo_prova_id: Optional[str] = None,
    skip: int = 0,
    limit: int = 100
):
    """Lista provas com filtros opcionais.

    Se grupo_prova_id for fornecido, retorna todas as variações desse grupo.
    Caso contrário, retorna apenas a primeira variação de cada grupo.
    Provas são filtradas por professor (usuário logado).
    """
    service = ProvaService(db)
    provas = await service.list_provas(
        professor_id=current_user.id,
        turma_id=turma_id,
        grupo_prova_id=grupo_prova_id,
        skip=skip,
        limit=limit
    )
    return provas


@router.get("/{prova_id}", response_model=ProvaResponse)
async def get_prova(
    prova_id: int,
    db: db_dependency,
    current_user: Usuario = Depends(get_current_user)
):
    """Busca uma prova específica por ID."""
    service = ProvaService(db)
    prova = await service.get_prova_by_id(prova_id, professor_id=current_user.id)

    if not prova:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail=f"Prova com ID {prova_id} não encontrada"
        )

    return prova


@router.post("/", response_model=ProvaResponse, status_code=status.HTTP_201_CREATED)
async def create_prova(
    data: ProvaCreate,
    db: db_dependency,
    current_user: Usuario = Depends(get_current_user)
):
    """Cria uma nova prova com questões e turma."""
    service = ProvaService(db)

    try:
        prova = await service.create_prova(data, professor_id=current_user.id)
        return prova
    except ValueError as e:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail=str(e)
        )


@router.put("/{prova_id}", response_model=ProvaResponse)
async def update_prova(
    prova_id: int,
    data: ProvaUpdate,
    db: db_dependency,
    current_user: Usuario = Depends(get_current_user)
):
    """Atualiza uma prova existente."""
    service = ProvaService(db)

    try:
        prova = await service.update_prova(prova_id, data, professor_id=current_user.id)

        if not prova:
            raise HTTPException(
                status_code=status.HTTP_404_NOT_FOUND,
                detail=f"Prova com ID {prova_id} não encontrada"
            )

        return prova
    except ValueError as e:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail=str(e)
        )


@router.delete("/{prova_id}", status_code=status.HTTP_204_NO_CONTENT)
async def delete_prova(
    prova_id: int,
    db: db_dependency,
    current_user: Usuario = Depends(get_current_user)
):
    """Deleta uma prova."""
    service = ProvaService(db)
    deleted = await service.delete_prova(prova_id, professor_id=current_user.id)

    if not deleted:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail=f"Prova com ID {prova_id} não encontrada"
        )

    return None


# Endpoints para cálculo e gestão de questões


@router.get("/{prova_id}/calculo", response_model=ProvaCalculoResponse)
async def get_calculo_prova(
    prova_id: int,
    db: db_dependency,
    current_user: Usuario = Depends(get_current_user)
):
    """
    Retorna cálculo detalhado da prova.

    Inclui valores brutos de cada questão, total bruto possível e fator de normalização.
    """
    service = ProvaService(db)
    prova = await service.get_prova_by_id(prova_id, professor_id=current_user.id)

    if not prova:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Prova não encontrada"
        )

    # Montar resposta de cálculo
    from app.constants.calculo_prova import VALOR_TOTAL_PROVA

    questoes_calculo = []
    total_bruto = 0.0

    for q in prova['questoes']:
        questao_calc = QuestaoCalculoResponse(
            questao_id=q['questao']['id'],
            titulo=q['questao']['titulo'],
            tipo_questao=q['questao']['tipo_questao'],
            nivel_peso=q['nivel_peso_personalizado'] or q['questao']['nivel_peso'],
            valor_bruto=q.get('valor_bruto', 0.0)
        )
        questoes_calculo.append(questao_calc)
        total_bruto += q.get('valor_bruto', 0.0)

    fator_normalizacao = VALOR_TOTAL_PROVA / total_bruto if total_bruto > 0 else 0

    return ProvaCalculoResponse(
        prova_id=prova_id,
        questoes=questoes_calculo,
        total_bruto_possivel=round(total_bruto, 2),
        fator_normalizacao=round(fator_normalizacao, 4)
    )


@router.post("/{prova_id}/questoes", status_code=status.HTTP_201_CREATED)
async def adicionar_questao(
    prova_id: int,
    data: QuestaoProvaCreate,
    db: db_dependency,
    current_user: Usuario = Depends(get_current_user)
):
    """Adiciona uma questão a uma prova existente."""
    service = ProvaService(db)

    try:
        questao_prova = await service.adicionar_questao_prova(
            prova_id=prova_id,
            questao_id=data.questao_id,
            ordem_questao=data.ordem_questao,
            nivel_peso_personalizado=data.nivel_peso_personalizado
        )
        return {"message": "Questão adicionada com sucesso", "id": questao_prova.id}
    except ValueError as e:
        raise HTTPException(status_code=status.HTTP_400_BAD_REQUEST, detail=str(e))


@router.delete("/{prova_id}/questoes/{questao_prova_id}", status_code=status.HTTP_204_NO_CONTENT)
async def remover_questao(
    prova_id: int,
    questao_prova_id: int,
    db: db_dependency,
    current_user: Usuario = Depends(get_current_user)
):
    """Remove uma questão de uma prova."""
    service = ProvaService(db)

    deleted = await service.remover_questao_prova(questao_prova_id)

    if not deleted:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Questão não encontrada na prova"
        )

    return None


@router.put("/{prova_id}/questoes/{questao_prova_id}")
async def atualizar_questao(
    prova_id: int,
    questao_prova_id: int,
    data: QuestaoProvaUpdate,
    db: db_dependency,
    current_user: Usuario = Depends(get_current_user)
):
    """Atualiza ordem ou nível de uma questão na prova."""
    service = ProvaService(db)

    questao_prova = await service.atualizar_questao_prova(
        questao_prova_id=questao_prova_id,
        ordem_questao=data.ordem_questao,
        nivel_peso_personalizado=data.nivel_peso_personalizado
    )

    if not questao_prova:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Questão não encontrada na prova"
        )

    return {"message": "Questão atualizada com sucesso"}


@router.get("/{prova_id}/nota")
async def calcular_nota_aluno(
    prova_id: int,
    matricula: str,
    db: db_dependency,
    current_user: Usuario = Depends(get_current_user)
):
    """
    Calcula nota final de um aluno em uma prova.

    Retorna nota normalizada para 10 pontos, pontuação bruta,
    total bruto possível e detalhamento por questão.
    """
    nota_service = NotaService(db)

    resultado = await nota_service.calcular_nota_final_aluno(prova_id, matricula)

    return resultado
