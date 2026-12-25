# FinGuard

> **Projeto em desenvolvimento — aproximadamente na metade da implementação.**
>
> O FinGuard é uma plataforma experimental de inteligência financeira que está sendo construída com foco em análise de risco de crédito, identificação de transações suspeitas e integridade contábil. A implementação está sendo feita por módulos; nem todos os componentes estão integrados ou prontos para uso.

## Visão geral

O objetivo do FinGuard é reunir três frentes de um sistema financeiro:

- **Motor financeiro:** representar contas, transações e lançamentos contábeis, aplicando regras de negócio como o equilíbrio entre débitos e créditos.
- **Serviço de inteligência:** disponibilizar análises iniciais de risco de crédito e de fraude por meio de uma API.
- **Camada de dados:** estruturar clientes, usuários, solicitações de crédito, transações, avaliações de risco, contas e livro-razão.

O projeto também prevê requisitos de autenticação, auditoria, rastreabilidade e relatórios. Esses pontos fazem parte do escopo documentado, mas não devem ser interpretados como funcionalidades já concluídas.

## Estado atual do projeto

O repositório contém documentação de requisitos e modelo de dados, uma primeira estrutura de banco relacional, um núcleo financeiro em Java e a estrutura inicial de uma API de inteligência em Python.

| Área | Situação observada no repositório |
|---|---|
| Requisitos e documentação | Documento SRS inicial e modelo de dados DBML/PDF |
| Banco de dados | Script inicial MySQL/MariaDB com tabelas, relacionamentos, constraints e triggers |
| Motor financeiro Java | Modelos iniciais de conta, transação, linha e lançamento contábil |
| Testes Java | Primeiros testes unitários com JUnit 5; estrutura ainda em evolução |
| Serviço de inteligência | Estrutura FastAPI, schemas, endpoints e regras-base iniciadas |
| Testes Python | Testes iniciais para saúde da API, crédito e fraude; integração ainda precisa ser ajustada |
| Integração entre módulos | Ainda não concluída |
| Interface de usuário | Não implementada no estado atual do repositório |

**Importante:** este README descreve o estado do código disponível no repositório, não apenas o escopo planejado. Os módulos ainda passam por implementação e ajustes; portanto, o projeto não deve ser considerado um sistema financeiro pronto para produção.

## Arquitetura planejada

A organização atual separa responsabilidades por domínio:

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
└── services/
    ├── financial-engine/
    │   ├── pom.xml
    │   └── src/
    │       ├── main/java/
    │       └── test/java/
    └── intelligence/
        ├── app/
        │   ├── core/
        │   ├── schemas/
        │   └── services/
        ├── ml/
        ├── tests/
        ├── .env.example
        └── requeriments.txt
```

A estrutura poderá mudar conforme os módulos forem amadurecendo e as integrações forem definidas.

## Tecnologias

### Motor financeiro
- Java 17
- Maven
- JUnit 5
- `BigDecimal` para valores monetários
- `LocalDateTime` para registros temporais
- Enums para tipos de conta, natureza dos lançamentos e estados de transação

### Serviço de inteligência
- Python
- FastAPI
- Pydantic
- Uvicorn
- Pytest
- HTTPX

### Banco de dados
- MySQL 8.x / MariaDB 10.5+
- InnoDB
- SQL
- DBML para documentação do modelo relacional

## Componentes implementados até aqui

### 1. Motor financeiro — Java

O módulo `services/financial-engine` contém as primeiras entidades do domínio financeiro:

- **Account:** identificador, nome, tipo de conta e estado de ativação.
- **transaction:** identificador, cliente, valor, moeda, estado e datas de criação/liquidação.
- **journalLine:** associação entre uma conta, a natureza do lançamento (débito/crédito) e o valor.
- **journalEntry:** agrupamento de linhas contábeis e validação do equilíbrio entre débitos e créditos antes da confirmação.

Entre as regras já representadas no código estão:

- Identificadores e nomes não podem ser vazios em determinadas entidades.
- Valores de transação e de linha contábil devem ser positivos.
- Uma transação precisa ser aprovada antes de ser liquidada.
- Uma conta inativa não pode receber uma nova linha contábil.
- Um lançamento exige pelo menos duas linhas e só pode ser confirmado quando os totais de débito e crédito são iguais.
- Um lançamento confirmado não aceita novas linhas pelo método de inclusão existente.

O módulo ainda precisa evoluir em validações, consistência de estados, encapsulamento das coleções, testes e integração com persistência.

### 2. Serviço de inteligência — Python

O módulo `services/intelligence` inicia uma API com FastAPI. O código atual declara os seguintes endpoints:

| Método | Endpoint | Finalidade |
|---|---|---|
| GET | `/health` | Verificação básica de saúde da API |
| POST | `/api/v1/credit/assess` | Avaliação inicial de risco de crédito |
| POST | `/api/v1/fraud/assess` | Avaliação inicial de risco de fraude |

As regras de análise presentes no repositório são determinísticas e baseadas em condições explícitas, como comprometimento de renda, valor solicitado, histórico de pagamento, valor da transação, frequência, distância geográfica e uso de novo dispositivo.

Essas regras são uma linha de base para desenvolvimento. **Não são modelos de Machine Learning treinados**, não representam probabilidades calibradas e não devem ser usadas para aprovar crédito, bloquear transações ou tomar decisões financeiras reais.

A pasta `ml/` está apenas iniciada; a existência dessa estrutura não significa que haja modelos treinados ou pipeline de treinamento funcional.

### 3. Banco de dados — MySQL/MariaDB

O modelo relacional inicial está documentado em:

- `database/diagramas/fingurad.dbml`
- `Docs/database/DATABASE_MODEL/FinGuard - Modelo de Dados.pdf`

O script `database/migrations/001_create_schema.sql` define estruturas para:

- Papéis e usuários internos;
- Clientes;
- Solicitações e avaliações de crédito;
- Transações e avaliações antifraude;
- Contas financeiras;
- Lançamentos contábeis e suas linhas.

O esquema utiliza chaves primárias, chaves estrangeiras, índices, restrições de valores e triggers para representar regras de integridade, como a imutabilidade de transações liquidadas e lançamentos contabilizados, além do equilíbrio entre débitos e créditos.

**Atenção antes de executar o SQL:** o script inicial contém comandos `DROP TABLE IF EXISTS` para as tabelas do esquema. Executá-lo novamente em um banco que já contenha dados pode apagar essas tabelas e seus registros. Use somente em ambiente local/de desenvolvimento com dados descartáveis, ou revise e adapte a migração antes de aplicá-la em qualquer banco que precise preservar dados.

## Requisitos

Para trabalhar nos módulos, você precisará de:

- JDK 17 ou superior;
- Maven;
- Python 3.10 ou superior;
- MySQL 8.x ou MariaDB 10.5+;
- Git.

## Executando os módulos

Os módulos ainda não possuem uma inicialização única na raiz do repositório. As instruções abaixo são pontos de partida para executar cada parte isoladamente, e não representam uma instalação completa do FinGuard.

### Motor financeiro (Java)

Entre na pasta do módulo:

```bash
cd services/financial-engine
```

Compile e execute os testes Maven:

```bash
mvn test
```

A classe de demonstração está em `src/main/java/com/finguard/financial/main.java`. A rotina de demonstração ainda está em desenvolvimento e pode exigir ajustes antes de ser executada diretamente.

### Serviço de inteligência (Python)

Entre na pasta do serviço:

```bash
cd services/intelligence
```

Crie e ative um ambiente virtual:

```bash
python -m venv .venv
```

No Windows:

```powershell
.venv\Scripts\Activate.ps1
```

No Linux/macOS:

```bash
source .venv/bin/activate
```

Instale as dependências usando o nome de arquivo atualmente presente no repositório:

```bash
pip install -r requeriments.txt
```

A inicialização da API e os testes dependem da conclusão dos ajustes de integração entre schemas, imports e serviços. Quando esses pontos estiverem alinhados, a aplicação poderá ser iniciada com Uvicorn e os testes executados com Pytest.

### Banco de dados

O script inicial está em:

```text
database/migrations/001_create_schema.sql
```

Ele pode ser aberto em um cliente SQL compatível com MySQL/MariaDB. Leia o aviso sobre os comandos de remoção de tabelas antes de executá-lo.

## Documentação do projeto

- [Documento de requisitos (SRS)](Docs/requerimentos/SRS.md)
- [Modelo de dados DBML](database/diagramas/fingurad.dbml)
- [Modelo de dados em PDF](Docs/database/DATABASE_MODEL/FinGuard%20-%20Modelo%20de%20Dados.pdf)
- [Serviço de inteligência](services/intelligence/README.md)

## Próximas etapas

O planejamento de desenvolvimento inclui:

- Corrigir e estabilizar os contratos entre schemas, endpoints e serviços Python;
- Completar e ampliar os testes automatizados dos módulos;
- Refinar as regras de transição de estado e as invariantes do motor financeiro;
- Definir a persistência e integrar os serviços ao banco de dados;
- Implementar autenticação, autorização e trilha de auditoria;
- Integrar as avaliações de crédito e fraude ao fluxo financeiro;
- Desenvolver relatórios e, posteriormente, uma interface de usuário;
- Evoluir a camada de Machine Learning com dados, treinamento, avaliação, versionamento e explicabilidade;
- Criar uma estratégia segura de migrações e configuração por ambiente.

## Segurança e uso

O FinGuard é um projeto em desenvolvimento e de caráter experimental/educacional. Não processe dinheiro real, não conecte contas bancárias reais e não utilize suas avaliações para decisões financeiras ou antifraude em produção.

Antes de qualquer implantação real, ainda seriam necessários, entre outros pontos, revisão de segurança, autenticação e autorização robustas, proteção de dados pessoais, observabilidade, tratamento de falhas, testes abrangentes, revisão das regras de negócio e validação dos modelos.

---

**Desenvolvimento:** [Kayo Julian](https://github.com/kayolindo58)
