# Laboratório • produção e rentabilidade

Use o inglês no relatório para o portfólio internacional. Esta trilha explica cada decisão em português. Os valores abaixo são sintéticos. As consultas foram conferidas em SQLite substituindo apenas a soma de data pelo equivalente date('2025-01-01','+'||(n-1)||' days'). A execução nativa no PostgreSQL e o relatório no Desktop ainda precisam de validação.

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

Leia a CTE recursiva que gera os dias. CROSS JOIN cria dois registros por dia. A chave composta impede duplicar uma linha no mesmo dia. A view agrega os atributos de produto e velocidade sem multiplicar registros. Percorra o cálculo com este teste.

```sql
SELECT * FROM runs WHERE day_id = 91 AND line_id = 'L2';
SELECT line_id, SUM(shortage), SUM(surplus), SUM(profit_p)/100.0 AS profit_gbp
FROM runs GROUP BY line_id ORDER BY line_id;
```

L1 deve mostrar 31.772 faltas e £456.312,40 de lucro. L2 deve mostrar 67.952 e £573.215,80. A linha mais lucrativa também perde mais pedidos em unidades. Verifique volume e mix antes de atribuir a diferença à eficiência. A consulta mensal em 03 usa LAG dentro de cada linha. Janeiro não tem comparação.

Para leitura no Power BI, no psql conectado ao northbridge crie uma conta dedicada. Use a solicitação interativa de senha.

```sql
CREATE ROLE factory_reader LOGIN;
\password factory_reader
GRANT CONNECT ON DATABASE northbridge TO factory_reader;
GRANT USAGE ON SCHEMA public TO factory_reader;
GRANT SELECT ON calendar, line, product, runs TO factory_reader;
```

## 3 • Power Query

No Desktop, abra Transformar dados → Nova fonte → Consulta em branco → Editor avançado. Crie uma consulta para cada arquivo em [query](../bi/query), com o nome exato sem extensão. Cole o conteúdo inteiro. Se mudou host ou porta, ajuste as quatro fontes. Escolha autenticação de banco de dados e factory_reader. [Conector PostgreSQL](https://learn.microsoft.com/power-query/connectors/postgresql).

|Consulta|Verificação antes de fechar e aplicar|
|---|---|
|Dates|365 datas distintas, tipo Data, Month de 2025-01 a 2025-12|
|Products|2 SKUs sem espaços, preço e custo em pence|
|Lines|2 códigos, velocidades 4 e 5|
|Runs|730 registros, quantidades inteiras, zero erros|

Use Importação. Ative perfil e qualidade das colunas. Não remova duplicatas para esconder erros. Investigue a chave no SQL. Não importe production junto com runs.

## 4 • Modelo e DAX

Na exibição Modelo remova relações automáticas indevidas. Crie Dates[day_id], Products[sku] e Lines[line_id] no lado 1, cada uma ligada à coluna homônima de Runs no lado muitos. Filtro único da dimensão para Runs, relações ativas. Marque Dates como tabela de datas usando work_date. Oculte chaves técnicas da fato e campos monetários brutos.

Na exibição de consulta DAX cole [validate.dax](../bi/validate.dax). Execute e confira as duas tabelas. Use a opção de atualizar o modelo com as alterações ou crie as 17 medidas em Modelagem → Nova medida, uma por vez, usando o nome sem colchetes seguido de = e a expressão. DEFINE sozinho não persiste medidas. Use separadores DAX padrão. Formate valores em £ com duas casas, taxas em % e contagens como inteiros. Use Profit MoM apenas em meses completos consecutivos, sem total. Exija Profit check zero nas 24 combinações de mês e linha.

## 5 • Relatório

Importe [theme.json](../bi/theme.json) em Exibição → Temas → Procurar temas. Use página personalizada 1440 × 810, fundo #F1F4FA, Segoe UI e margens de 40 px. O [SVG](../bi/overview.svg) é uma referência estática. Construa gráficos nativos para manter interatividade e acessibilidade. Use formas arredondadas atrás dos visuais, navegador de páginas e o rótulo Synthetic em todas as páginas.

|Página|Construção e teste|
|---|---|
|Overview|Segmentadores Month, line_id e label. Quatro cartões de 328 × 134 em y=178 com Operating profit, Revenue, Margin e Packs sold. Colunas por Month com Operating profit em milhares, destaque abr–jun. À direita use barras para Quality net annual e Repair net annual, sempre com título anual fixo. Rodapé com conclusão do ano identificada como fixa.|
|Production|Matriz Month → line_id → label com Plan attainment, Reject rate, Unfilled packs e Surplus packs. Gráfico combinado de downtime em soma e Reject rate em eixo secundário por mês. Filtre L2 e compare abril com março. Use tooltip com gross e good.|
|Investment|Cascata de receita até lucro usando subtotais e custos com sinal negativo ou matriz com Revenue, Variable cost, Contribution e Operating profit. Compare Quality benefit e Repair benefit por linha em barras agrupadas. Exiba os custos únicos em texto e os dois cartões líquidos anuais separados dos benefícios filtrados.|

Sincronize segmentadores. Selecione L1 e confirme Repair benefit zero. Os dois valores líquidos anuais ignoram filtros por desenho e só valem para o conjunto fixo de 2025. Limpe filtros, atualize e confira os totais.

## 6 • Decisão e evidência

|Controle anual|Esperado|
|---|---:|
|Produção bruta / boa / vendida|1.442.537 / 1.378.105 / 1.360.381|
|Receita / lucro operacional|£4.241.189,05 / £1.029.528,20|
|Margem|24,27%|
|Qualidade antes e depois de £25.000|£60.659,90 / £35.659,90|
|Reparo antes e depois de £9.000|£11.422,44 / £2.422,44|

O segundo trimestre perdeu 40.340 unidades de demanda. Isso inclui outras causas além da falha. Simule reduzir rejeição em dois pontos percentuais sem elevar a produção bruta. O piloto de qualidade precisa realizar cerca de 41,2% do benefício previsto para cobrir o custo. O reparo precisa de 78,8%. Priorize qualidade, acompanhe quatro semanas comparáveis por SKU e linha, valide venda incremental e refaça a conta antes de investir. A hipótese de vender cada unidade recuperada até o limite contratado precisa ser confirmada.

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
git commit -m "feat: deliver three interactive report pages and filter tests"
git push -u origin lab/desktop-validation
```

Execute cada par apenas quando a entrega correspondente existir. Abra uma revisão contra a branch de origem. Na entrevista demonstre a linha 91/L2, altere um filtro e explique por que recuperar capacidade sem demanda não aumenta o lucro.