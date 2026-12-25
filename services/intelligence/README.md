
# FinGuard Intelligence Service

Serviço de inteligência financeira do FinGuard, desenvolvido com Python e FastAPI.

## Objetivo

Disponibilizar uma API para avaliação de risco de crédito e detecção de transações suspeitas.

## Tecnologias

- Python
- FastAPI
- Pydantic
- Uvicorn
- Pytest
- HTTPX

## Funcionalidades

- Health check da aplicação.
- Avaliação inicial de risco de crédito.
- Análise antifraude baseada em regras.
- Validação de dados com Pydantic.
- Testes automatizados.

## Estrutura

- app/core: configurações.
- app/schemas: contratos e validações.
- app/services: regras de análise.
- tests: testes automatizados.

## Instalação

Crie um ambiente virtual:

    python -m venv .venv

Ative o ambiente e instale as dependências:

    pip install -r requirements.txt

## Executar

    python -m uvicorn app.main:app --reload

## Testes

    python -m pytest -v

## Documentação

Com a API em execução:

    http://127.0.0.1:8000/docs

## Limitações atuais

Os mecanismos de análise utilizam regras determinísticas didáticas.

Não são modelos de Machine Learning treinados, não representam probabilidades calibradas e não devem ser utilizados para decisões financeiras reais.

## Próximas evoluções

- Treinamento de modelos de Machine Learning.
- Versionamento dos modelos.
- Persistência dos resultados.
- Explicabilidade das avaliações.
- Integração com os demais serviços do FinnGuard.
