# Laboratório • produção e rentabilidade

Use o inglês no relatório para o portfólio internacional. Esta trilha explica cada decisão em português. Os valores abaixo são sintéticos. As consultas foram conferidas em SQLite adaptando soma de datas e EXTRACT. A execução nativa no PostgreSQL e o relatório no Desktop ainda precisam de validação.

## 1 • Ambiente Windows

1. Instale [Git for Windows](https://git-scm.com/download/win), [PostgreSQL para Windows](https://www.postgresql.org/download/windows/) com servidor, Command Line Tools e pgAdmin, e [Power BI Desktop](https://www.microsoft.com/en-us/download/details.aspx?id=58494) x64. Use a porta 5432 e guarde a senha localmente. Não precisa de Python, Docker ou conta de publicação.
2. Abra o PowerShell. Se psql não estiver no PATH, adicione a pasta bin da versão instalada em C:\Program Files\PostgreSQL e reabra o terminal. Confira git --version e psql --version.
3. Clone a branch de implementação enquanto ela estiver aberta. Após o merge, clone main sem -b.

```powershell
git clone -b feature/production-profit https://github.com/JoalysonLima/service-operations-kpi-dashboard.git
cd service-operations-kpi-dashboard
git switch -c lab/desktop-validation
psql -h localhost -U postgres -d postgres -c "CREATE DATABASE northbridge;"
```

## 2 • SQL antes do painel

Execute uma linha de cada vez. Pare se houver erro. Use um banco novo. Os dois primeiros arquivos criam objetos e não devem ser reaplicados ao mesmo banco. No pgAdmin, conecte-se ao banco correto e abra cada arquivo no Query Tool.

```powershell
psql -h localhost -U postgres -d northbridge -v ON_ERROR_STOP=1 -f sql/01_factory.sql
psql -h localhost -U postgres -d northbridge -v ON_ERROR_STOP=1 -f sql/02_runs.sql
psql -h localhost -U postgres -d northbridge -v ON_ERROR_STOP=1 -f sql/03_checks.sql
psql -h localhost -U postgres -d northbridge -v ON_ERROR_STOP=1 -f sql/04_regression.sql
```

Leia a CTE recursiva que gera os dias. CROSS JOIN cria oito registros por dia. A chave composta impede duplicar um lote da mesma linha e canal no mesmo dia. A view agrega os atributos de produto e velocidade sem multiplicar registros. Percorra o cálculo com este teste.

```sql
SELECT * FROM runs WHERE day_id = 1552 AND line_id = 'L2';
SELECT line_id, SUM(shortage), SUM(surplus), SUM(profit_p)/100.0 AS profit_gbp
FROM runs GROUP BY line_id ORDER BY line_id;
```

O primeiro teste deve retornar dois lotes em 01/04/2025. O segundo soma os cinco anos. Use 03 para comparar meses consecutivos por linha e 04 para validar sazonalidade e totais.

Para leitura no Power BI, no psql conectado ao northbridge crie uma conta dedicada. Use a solicitação interativa de senha.

```sql
CREATE ROLE factory_reader LOGIN;
\password factory_reader
GRANT CONNECT ON DATABASE northbridge TO factory_reader;
GRANT USAGE ON SCHEMA public TO factory_reader;
GRANT SELECT ON calendar, line, product, channel, runs TO factory_reader;
```

## 3 • Power Query

No Desktop, abra Transformar dados → Nova fonte → Consulta em branco → Editor avançado. Crie uma consulta para cada arquivo em [query](../bi/query), com o nome exato sem extensão. Cole o conteúdo inteiro. Se mudou host ou porta, ajuste as cinco fontes. Escolha autenticação de banco de dados e factory_reader. [Conector PostgreSQL](https://learn.microsoft.com/power-query/connectors/postgresql).

|Consulta|Verificação antes de fechar e aplicar|
|---|---|
|Dates|1.826 datas distintas, tipo Data, Month de 2021-01 a 2025-12|
|Products|4 SKUs sem espaços, preço e custo base de 2021 em pence|
|Lines|4 códigos, velocidades 4 e 5|
|Channels|2 canais, desconto em pence|
|Runs|14.608 registros, quantidades inteiras, zero erros|

Use Importação. Ative perfil e qualidade das colunas. Não remova duplicatas para esconder erros. Investigue a chave no SQL. Não importe production junto com runs.

## 4 • Modelo e DAX

Na exibição Modelo remova relações automáticas indevidas. Crie Dates[day_id], Products[sku] , Lines[line_id] e Channels[channel_id] no lado 1, cada uma ligada à coluna homônima de Runs no lado muitos. Filtro único da dimensão para Runs, relações ativas. Marque Dates como tabela de datas usando work_date. Oculte chaves técnicas da fato e campos monetários brutos.

Na exibição de consulta DAX cole [validate.dax](../bi/validate.dax). Execute e confira as duas tabelas. Use a opção de atualizar o modelo com as alterações ou crie as 23 medidas em Modelagem → Nova medida, uma por vez, usando o nome sem colchetes seguido de = e a expressão. DEFINE sozinho não persiste medidas. Use separadores DAX padrão. Formate valores em £ com duas casas, taxas em % e contagens como inteiros. Use Profit MoM apenas em meses completos consecutivos, sem total. Exija Profit check zero nas 240 combinações de mês e linha.

## 5 • Relatório

Importe [theme.json](../bi/theme.json) em Exibição → Temas. Use 1440 × 940, fundo #F6F7FA, cartões arredondados brancos e destaque #15151B. Reproduza o [SVG](../bi/overview.svg) com visuais nativos. A imagem é uma prévia estática de 2025. Configure navegador de páginas e segmentadores de ano único, linha e canal. Mantenha Synthetic visível.

1. Overview • cartões Operating profit, Revenue, Margin e Demand fulfilled com minigráficos por mo. Exiba Profit YoY e Revenue YoY como percentuais. Margin pp e Fulfilment pp já estão em pontos percentuais. Combine colunas cinza Profit PY e linha violeta Operating profit no mesmo eixo por mo. Ordene as linhas por Demand fulfilled, crie matriz por label e rosca por Revenue. Use yr=2025 inicialmente.
2. Production • abra Month por linha e produto. Compare Reject rate, downtime, Unfilled packs, Surplus packs e Plan attainment. Isole L2 no segundo trimestre de 2025. Compare com 2024 e controle o mix. Em 2021 deixe comparações anuais em branco.
3. Channels • use channel_name nas colunas de uma matriz com receita, margem, volume e atendimento. Compare por SKU. O desconto por unidade não explica sozinho a diferença, pois demanda e sobras também variam.
4. Investment • compare Repair benefit e Quality benefit por mês. Exiba Quality net annual e Repair net annual apenas em cartões rotulados «2025 completo • todos os canais». Esses dois cartões ignoram filtros. Selecionar L1 deve zerar Repair benefit. Não some os cenários.

## 6 • Reconciliação

|Ano|Receita GBP|Lucro GBP|Unidades vendidas|
|---|---:|---:|---:|
|2021|7483558.04|1010499.60|2450365|
|2022|7899738.98|705600.67|2488638|
|2023|8647541.89|1080794.11|2523450|
|2024|9177669.35|1444808.71|2560065|
|2025|9523238.22|1750227.32|2586090|

Em 2025, confira 2.916.562 produzidas, 2.795.223 aprovadas e 2.784.564 demandadas. O lucro do varejo deve ser £1.139.608,62 e o do atacado £610.618,70. Os totais da consulta DAX são anuais. Valide os dois cenários com 03.

## 7 • Histórico de execução pessoal

Salve como projeto Power BI (.pbip) dentro de bi, incluindo as pastas Report e SemanticModel. Se necessário habilite a opção de projeto nas configurações de recursos de visualização e reinicie o Desktop. Depois de cada etapa, revise git status e git diff --cached antes de confirmar. Nunca inclua senha, cache ou caminho pessoal. Registre evidências reais, com capturas sem credenciais em docs/evidence. Não atribua resultados simulados a uma empresa real.

```powershell
git add docs/evidence
git commit -m "test: record native PostgreSQL reconciliation"
git add bi
git commit -m "feat: persist Power Query model and active relationships"
git add bi docs/evidence
git commit -m "test: reconcile DAX totals and monthly line results"
git add bi docs/evidence
git commit -m "feat: deliver four interactive report pages and filter tests"
git push -u origin lab/desktop-validation
```

Execute cada par apenas quando a entrega correspondente existir. Abra uma revisão contra a branch de origem. Na entrevista demonstre a operação 1552/L2, altere um filtro e explique por que recuperar capacidade sem demanda não aumenta o lucro.