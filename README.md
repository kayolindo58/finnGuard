# FinGuard — Financial Intelligence Platform

> **Status: em desenvolvimento.** O FinGuard é uma plataforma demonstrativa de inteligência financeira. O projeto está sendo construído por módulos e ainda não está integrado nem pronto para uso em produção.

O FinGuard tem como objetivo reunir análise de crédito, detecção de fraudes e gerenciamento de operações financeiras em uma única aplicação modular. A proposta é demonstrar conhecimentos de desenvolvimento full stack, arquitetura de software, modelagem de dados, engenharia financeira e Machine Learning.

O sistema utilizará exclusivamente dados sintéticos ou públicos em seu contexto demonstrativo. **Não movimentará dinheiro real.**

---

## Visão do produto

A plataforma será organizada em seis áreas funcionais:

| Área | Objetivo |
|---|---|
| **Análise de crédito** | Avaliar o perfil financeiro de clientes, estimar risco de inadimplência, gerar scores e classificar perfis. |
| **Detecção de fraudes** | Analisar transações, identificar padrões suspeitos, calcular níveis de risco e produzir alertas para investigação. |
| **Motor financeiro** | Gerenciar contas e transações, registrar débitos e créditos por partidas dobradas e representar liquidações, estornos e conciliações. |
| **Dashboard administrativo** | Apresentar indicadores, histórico de operações, avaliações de risco, alertas e relatórios. |
| **Autenticação e permissões** | Gerenciar usuários, sessões e níveis de acesso. |
| **Auditoria** | Manter registros rastreáveis das operações e das decisões realizadas pelos módulos. |

Essas funcionalidades representam o **escopo pretendido**. A tabela de progresso abaixo diferencia o que já possui estrutura no repositório do que ainda precisa ser desenvolvido.

## Estado atual do desenvolvimento

O repositório já contém documentação inicial, um modelo relacional, a estrutura do motor financeiro em Java e uma API inicial de inteligência em Python.

| Componente | Situação atual |
|---|---|
| Requisitos e documentação | Documento SRS e modelo de dados inicial |
| Banco de dados | Script MySQL/MariaDB com tabelas, relacionamentos, constraints e triggers |
| Motor financeiro Java | Entidades e regras iniciais para contas, transações e partidas dobradas |
| Testes Java | Primeiros testes com JUnit 5; cobertura e estrutura ainda em evolução |
| Serviço de inteligência Python | API FastAPI com endpoints iniciais de crédito e fraude |
| Machine Learning | Estrutura inicial; ainda não há modelos treinados e validados |
| Backend de aplicação PHP | Previsto no escopo; ainda não implementado no repositório |
| Frontend HTML, CSS e JavaScript | Previsto; interface ainda não implementada |
| Dashboard administrativo | Planejado |
| Autenticação, permissões e auditoria | Requisitos previstos; implementação pendente |
| Integração entre módulos | Em desenvolvimento; ainda não concluída |
| Docker e ambiente integrado | Planejados |

**Importante:** ter um endpoint, uma entidade ou uma tabela criada não significa que o fluxo completo correspondente esteja funcional. Os módulos ainda precisam de correções, testes, persistência e integração.

---

## Arquitetura e tecnologias

A arquitetura proposta separa as responsabilidades por domínio, permitindo que cada módulo evolua de forma independente antes da integração.

| Camada | Tecnologia | Responsabilidade prevista |
|---|---|---|
| Frontend | HTML, CSS e JavaScript | Interface, formulários, visualização de dados e dashboard |
| Backend da aplicação | PHP | Regras de aplicação, comunicação entre interface, banco e serviços |
| Motor financeiro | Java 17 | Operações financeiras, validações e escrituração por partidas dobradas |
| Inteligência e ML | Python e FastAPI | Avaliações de crédito, análise antifraude e futura execução de modelos |
| Banco de dados | MySQL | Persistência de usuários, clientes, contas, transações e avaliações |
| Infraestrutura e versionamento | Docker, Git e GitHub | Padronização do ambiente, versionamento e colaboração |

### Estrutura existente no repositório

A estrutura abaixo representa os diretórios identificados atualmente:

```text
FinGuard/
├── Docs/
│   ├── database/
│   │   └── DATABASE_MODEL/
│   └── requerimentos/
│       └── SRS.md
├── database/
│   ├── diagramas/
│   │   └── fingurad.dbml
│   └── migrations/
│       └── 001_create_schema.sql
├── services/
│   ├── financial-engine/
│   │   ├── pom.xml
│   │   └── src/
│   │       ├── main/java/
│   │       └── test/java/
│   └── intelligence/
│       ├── app/
│       │   ├── core/
│       │   ├── schemas/
│       │   └── services/
│       ├── ml/
│       ├── tests/
│       ├── .env.example
│       └── requeriments.txt
├── .gitignore
└── README.md
```

A organização poderá mudar conforme o backend PHP, a interface e a infraestrutura forem adicionados. A estrutura futura não deve ser confundida com diretórios já implementados.

---

## Módulos existentes

### 1. Motor financeiro — Java

Local: `services/financial-engine`

O módulo contém as primeiras entidades do domínio financeiro:

- **Account:** representa uma conta, com identificador, nome, tipo e estado de ativação.
- **Transaction:** representa uma transação, com cliente, valor, moeda, estado e datas.
- **JournalLine:** associa uma conta à natureza do lançamento (débito ou crédito) e a um valor.
- **JournalEntry:** agrupa linhas contábeis e verifica o equilíbrio entre débitos e créditos.

Entre as regras já representadas no código estão:

- Valores de transação e de linha contábil devem ser positivos.
- Uma transação precisa ser aprovada antes de ser liquidada.
- Uma conta inativa não pode receber uma nova linha contábil.
- Um lançamento exige pelo menos duas linhas.
- Um lançamento só pode ser confirmado quando os totais de débito e crédito são iguais.
- Um lançamento confirmado não aceita novas linhas pelo método de inclusão existente.

O módulo ainda precisa evoluir em validações, transições de estado, encapsulamento das coleções, testes e integração com persistência. Liquidação, estorno e conciliação fazem parte do escopo do produto, mas não devem ser considerados fluxos completos apenas pela existência das entidades atuais.

### 2. Serviço de inteligência — Python

Local: `services/intelligence`

O módulo inicia uma API com FastAPI e declara os seguintes endpoints:

| Método | Endpoint | Finalidade |
|---|---|---|
| GET | `/health` | Verificação básica de saúde da API |
| POST | `/api/v1/credit/assess` | Avaliação inicial de risco de crédito |
| POST | `/api/v1/fraud/assess` | Avaliação inicial de risco de fraude |

As regras atualmente presentes são determinísticas e utilizam condições explícitas, como comprometimento de renda, valor solicitado, histórico de pagamento, valor e frequência de transações, distância geográfica e uso de novo dispositivo.

**Essas regras ainda não são modelos de Machine Learning treinados.** Não representam probabilidades calibradas e não devem ser usadas para aprovar crédito, bloquear transações ou tomar decisões financeiras reais. A pasta `ml/` é uma estrutura inicial, não um pipeline de treinamento concluído.

Também existem ajustes pendentes entre schemas, imports, serviços e testes antes de considerar a API estável.

### 3. Banco de dados — MySQL/MariaDB

Arquivos principais:

- `database/diagramas/fingurad.dbml`
- `Docs/database/DATABASE_MODEL/FinGuard - Modelo de Dados.pdf`
- `database/migrations/001_create_schema.sql`

O modelo inicial contempla estruturas para:

- Papéis e usuários internos;
- Clientes;
- Solicitações e avaliações de crédito;
- Transações e avaliações antifraude;
- Contas financeiras;
- Lançamentos contábeis e linhas de lançamento.

O esquema utiliza chaves primárias e estrangeiras, índices, restrições e triggers para representar regras de integridade, incluindo regras relacionadas à imutabilidade de operações contabilizadas e ao equilíbrio entre débitos e créditos.

> **Atenção:** o script `001_create_schema.sql` contém comandos `DROP TABLE IF EXISTS`. Executá-lo novamente em um banco com dados pode apagar tabelas e registros. Utilize-o somente em ambiente local com dados descartáveis ou revise a migração antes de aplicá-la em qualquer banco que precise preservar informações.

---

## Requisitos para desenvolvimento

- JDK 17 ou superior;
- Maven;
- Python 3.10 ou superior;
- MySQL 8.x ou MariaDB 10.5+;
- Git.

PHP, Docker e ferramentas de frontend farão parte do ambiente conforme essas camadas forem implementadas.

## Executando os módulos atuais

Ainda não existe uma inicialização única na raiz do repositório. Os passos abaixo executam ou preparam cada módulo separadamente.

### Motor financeiro (Java)

```bash
cd services/financial-engine
mvn test
```

A classe de demonstração está em `src/main/java/com/finguard/financial/main.java`. A rotina de demonstração ainda está em desenvolvimento e pode exigir ajustes para execução direta.

### Serviço de inteligência (Python)

```bash
cd services/intelligence
python -m venv .venv
```

Ativação no Windows:

```powershell
.venv\Scripts\Activate.ps1
```

Ativação no Linux/macOS:

```bash
source .venv/bin/activate
```

Instalação das dependências, utilizando o nome de arquivo presente atualmente no repositório:

```bash
pip install -r requeriments.txt
```

A inicialização da API e a execução dos testes dependem da conclusão dos ajustes de integração entre schemas, imports e serviços. Portanto, estes comandos representam a preparação do ambiente, não uma garantia de que todos os fluxos estejam funcionais.

### Banco de dados

O script inicial está em:

```text
database/migrations/001_create_schema.sql
```

Abra-o em um cliente compatível com MySQL/MariaDB e leia o aviso sobre os comandos de remoção de tabelas antes de executá-lo.

---

## Documentação

- [Documento de requisitos (SRS)](Docs/requerimentos/SRS.md)
- [Modelo de dados DBML](database/diagramas/fingurad.dbml)
- [Modelo de dados em PDF](Docs/database/DATABASE_MODEL/FinGuard%20-%20Modelo%20de%20Dados.pdf)
- [Documentação do serviço de inteligência](services/intelligence/README.md)

## Roadmap

1. Corrigir e estabilizar schemas, imports, endpoints e serviços Python.
2. Consolidar testes automatizados do motor financeiro e da API.
3. Refinar regras de negócio e transições de estado do motor financeiro.
4. Implementar o backend PHP e definir os contratos de comunicação entre os módulos.
5. Implementar frontend, autenticação e controle de permissões.
6. Integrar os módulos ao MySQL e desenvolver os fluxos de auditoria.
7. Construir o dashboard administrativo, indicadores e relatórios.
8. Desenvolver e validar modelos de Machine Learning com dados sintéticos ou públicos.
9. Padronizar o ambiente de desenvolvimento e execução com Docker.
10. Ampliar testes de integração, documentação e validações de segurança.

## Segurança e limites de uso

O FinGuard é uma plataforma demonstrativa em desenvolvimento. Não deve ser conectado a contas bancárias reais, utilizado para movimentar dinheiro ou empregado para decisões reais de crédito e antifraude.

Antes de qualquer uso em produção seriam necessárias, entre outras medidas, revisão de segurança, autenticação e autorização robustas, proteção de dados pessoais, observabilidade, tratamento de falhas, testes abrangentes, validação das regras financeiras e avaliação rigorosa dos modelos.

---

**Desenvolvimento:** [Kayo Julian](https://github.com/kayolindo58)
