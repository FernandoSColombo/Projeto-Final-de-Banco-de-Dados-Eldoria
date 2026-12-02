# Eldória: Investigação e Modelagem de Banco de Dados (GameDB)

Projeto acadêmico de Banco de Dados I voltado à engenharia reversa, auditoria de integridade, controle de permissões e gestão de transações na economia de um MMORPG fictício (Eldoria Online). O trabalho reúne modelagem conceitual e lógica, documentação técnica, scripts SQL corrigidos e evidências de validação sobre o ambiente de dados.

## Funcionalidades

* **Engenharia reversa e modelagem:** Reconstrução de MER, DER e modelo lógico identificando tabelas, atributos, chaves primárias e estrangeiras, cardinalidades, restrições e desvios em relação às regras de negócio, além da proposta de modelo corrigido[cite: 4, 5].
* **Auditoria de regras e correções SQL:** Identificação catalogada de falhas (`F01`, `F02` etc.) envolvendo saldos não negativos, itens únicos, itens descontinuados, consolidação de inventário por personagem e item e consistência de compras concluídas ou canceladas, com evidências antes e depois[cite: 5, 6].
* **Testes de DCL e DTL:** Verificação de privilégios por conta real do MySQL (`SHOW GRANTS`, `GRANT` e `REVOKE`) e validação controlada de cenários transacionais em `InnoDB` usando `START TRANSACTION`, `COMMIT`, `ROLLBACK` e `SAVEPOINT`[cite: 6].

## Tecnologias e Estrutura

* **Linguagens e ferramentas:** SQL (MySQL / `InnoDB`), Markdown e documentos em PDF para modelagem, regras e relatórios[cite: 4, 5, 6].
* **Organização dos arquivos:** O diretório `Avaliação BD P2/` reúne os scripts `01_eldoria_db corrigido.sql`, `02_eldoria_contas_corrigido.sql` e `03_eldoria_operacoes_corrigido.sql`, o relatório `relatorioSQL03.md` e os documentos `Contas_e_autorização.pdf`, `DER e modelo lógico.pdf`, `Fichas.pdf` e `MER.pdf`[cite: 4].

## Como Executar

1. Clone ou baixe este repositório para a sua máquina local.
2. Prepare o ambiente conforme o tipo do projeto:
   * Leia primeiro `MER.pdf`, `DER e modelo lógico.pdf`, `Fichas.pdf`, `Contas_e_autorização.pdf` e `Avaliação BD P2/relatorioSQL03.md` para entender as entidades, restrições e achados documentados[cite: 4, 5, 6].
   * Abra seu servidor ou cliente MySQL com suporte a `InnoDB` e execute os scripts na ordem: primeiro `01_eldoria_db corrigido.sql`, depois `02_eldoria_contas_corrigido.sql` e, por fim, `03_eldoria_operacoes_corrigido.sql`[cite: 4, 6].
   * Ao testar cenários de operação ou permissões, faça isso de forma controlada em ambiente restaurável e conectando-se com as respectivas contas quando validar privilégios[cite: 5, 6].
3. Teste os fluxos principais conferindo as tabelas, as permissões aplicadas com `SHOW GRANTS` e o comportamento das transações e consultas após as correções[cite: 6].

## Aprendizados

Consolidou na prática a conexão entre modelagem relacional (MER, DER e modelo lógico), DDL, DML, DQL, DCL e DTL, reforçando a importância de comprovar falhas com evidências SQL, preservar a atomicidade das operações e restringir privilégios ao mínimo necessário[cite: 5, 6].
