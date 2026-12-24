# FINNGUARD

## objetivo

desenvolver uma plataforma de inteligencia financeira.

## Requisitos funcionais:

- RF001 cadastrar clientes.
- RF002 autenticar usuarios.
- RF003 avaliar risco de creditos.
- RF004 detectar transações suspeitas.
- RF005 registrar pagamentos.
- RF006 consultar livro-razão.
- RF007 gerar relatorios financeiros.
- RF008 registrar ventos de auditoria.

## Requisitos não funcionais

- RNF001 Segurança de autenticação.
- RNF002 Integridade dos registros financeiros.
- RNF003 Disponibilidade de aplicação.
- RNF004 Responsividade da interface. 
- RNF005 Rastreabilidade das operações.
- RNF006 Manutenibilidade do código.

## Regras de negocio

\| 1. Todo lançamento contábil deve possuir débitos e créditos equilibrados.
\| 2. Uma transação liquidada não pode ser excluída ou editada diretamente.
\| 3. Uma operação suspeita deve poder ser encaminhada para investigação.
\| 4. Uma avaliação de crédito deve armazenar  a versão do modelo utilizado.
\| 5. Uma transação não pode ser liquidada duas vezes.
\| 6. Uma operação pendente não pode ser contabilizada como liquidada.
