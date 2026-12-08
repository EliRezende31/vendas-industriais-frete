# Vendas Industriais: onde o frete pesa mais?

Este projeto analisa vendas industriais fictícias de 2024 para responder: **em quais regiões e modais o frete mais pesa em relação às vendas líquidas, e por onde vale começar a investigação?**

O principal achado apareceu no rodoviário. Nordeste e Centro-Oeste venderam por cerca de **R$ 208/t**, mas o frete custou **R$ 44,67/t no Nordeste**, contra **R$ 36,58/t no Centro-Oeste**. A diferença indica onde olhar primeiro; não prova por que o frete custou mais.

## Painel no Power BI

### Visão geral

Tonelagem, vendas líquidas, custo e peso do frete, com ranking por região e evolução mensal. Os filtros de região, modal e período recalculam os indicadores.

![Visão geral: o frete representou 15,87% das vendas líquidas em 2024 e teve maior peso no Nordeste](visao-geral.png)

### Diagnóstico de frete

Comparação do frete por tonelada entre regiões e modais. A tabela também mostra o custo em reais e o valor líquido vendido por tonelada, para distinguir gasto absoluto de peso relativo.

![Diagnóstico: comparação em reais por tonelada por região e modal](diagnostico-frete.png)

## Abrir o painel interativo

Baixe [`analise_frete_portfolio.pbix`](analise_frete_portfolio.pbix) e abra no **Power BI Desktop**. Os dados fictícios já estão no arquivo: você pode explorar os filtros e inspecionar as medidas DAX e o modelo sem atualizar a fonte. Suas alterações ficam na sua cópia local.

Para atualizar os dados em outro computador, baixe também [`vendas_industriais_ficticias.csv`](vendas_industriais_ficticias.csv). No Power Query, abra a consulta `base_painel_frete`, edite a etapa **Origem** para apontar para o CSV baixado e clique em **Fechar e aplicar**. Sem filtros, o painel deve mostrar **168.614,600 t**, **R$ 34.835.116,44** em vendas líquidas e **15,87%** de peso do frete.

## Como o projeto foi construído

1. **Python:** conferência do CSV original, da quantidade de itens e de notas distintas e da chave composta número da nota + número do item.
2. **PostgreSQL (Supabase):** carga da base, filtro das notas emitidas e consultas de validação por mês, região e modal. A consulta em nível de item foi exportada para CSV.
3. **Power Query:** importação do CSV, com tipos de dados e localidade explícitos para interpretar corretamente o ponto decimal do arquivo.
4. **Power BI e DAX:** modelagem em estrela com uma fato no nível de item de nota e duas dimensões, Calendário e Região. As relações são de um para muitos, com filtros das dimensões para a fato. As medidas recalculam sob os filtros; os cartões HTML cuidam só da apresentação.

Fluxo utilizado: **PostgreSQL → CSV → Power BI Desktop**. Nesta versão, a atualização é manual: uma nova exportação substitui o CSV de entrada.

As consultas da base do painel, conferência dos totais, evolução mensal e diagnóstico por modal estão em [`sql/analise_frete.sql`](sql/analise_frete.sql).

## Regras e conferências

| Indicador | Como foi calculado |
| --- | --- |
| Tonelagem total | Soma da quantidade em toneladas |
| Vendas líquidas de produtos | Soma do valor dos produtos menos os descontos, sem frete cobrado |
| Custo de frete | Soma do custo de transporte registrado por item |
| Peso do frete | Custo total de frete dividido pelas vendas líquidas de produtos |
| Frete por tonelada | Custo total de frete dividido pelas toneladas do recorte |

O peso do frete é **uma divisão entre totais**, não a média simples dos percentuais dos itens ou regiões. O recorte de notas emitidas foi conferido entre SQL e Power BI: **3.317 itens, 168.614,600 t e 15,87% de peso do frete**.

## O que eu investigaria a seguir

Na base fictícia, o **Nordeste rodoviário** tem o maior peso do frete (**21,49%**), mas o **Centro-Oeste rodoviário** tem um gasto absoluto ligeiramente maior (**R$ 1,30 mi**, contra **R$ 1,26 mi**). A prioridade muda conforme a pergunta: impacto nas vendas ou gasto em reais.

Antes de sugerir mudança de modal ou negociação de tarifa, eu compararia rotas, distâncias, contratos e composição dos embarques. A base é sintética e não permite atribuir a diferença a nenhum desses fatores.
