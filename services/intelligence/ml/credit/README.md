# FinGuard Credit Risk Model

## Objetivo

Treinar um modelo de classificação para identificar padrões
associados à classificação de crédito bom ou ruim.

## Dataset

OpenML - German Credit Data (credit-g).

Quantidade de observações: 1000.

## Algoritmo

Regressão Logística.

## Pré-processamento

- Imputação de dados ausentes.
- Padronização de variáveis numéricas.
- Codificação One-Hot de variáveis categóricas.

## Separação

- 80% treinamento.
- 20% teste.
- Random state: 42.
- Separação estratificada.

## Classe positiva

bad = 1.

## Métricas

Registrar os resultados de:

- Accuracy
- Precision
- Recall
- F1-score
- ROC-AUC

## Limitações

O dataset é pequeno, histórico e não representa
necessariamente a população brasileira atual.

O modelo é experimental e não deve ser usado
para decisões reais de concessão de crédito.

## Execução

Na pasta services/intelligence:

    python -m ml.credit.train

    python -m ml.credit.evaluate

    python -m pytest -v