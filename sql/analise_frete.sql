-- Vendas Industriais: onde o frete pesa mais?
-- PostgreSQL | base fictícia de 2024 | consultas somente de leitura.
-- Pré-requisito: carregar o CSV sintético em public.vendas_industriais,
-- mantendo uma linha por combinação de numero_nota e numero_item.

-- 1. Base do painel: exportar somente este resultado para base_painel_frete.csv.
-- Manter todos os 3.317 itens emitidos; não exportar só a prévia de 100 linhas.
-- O valor líquido considera o desconto, mas não inclui o frete cobrado.
SELECT
    data_emissao,
    codigo_cliente,
    regiao_destino,
    modal,
    quantidade_t AS quantidade_ton,
    custo_frete_brl AS custo_frete,
    valor_produto_brl - desconto_brl AS valor_liquido
FROM public.vendas_industriais
WHERE situacao = 'Emitida';

-- 2. Conferência do total: 3.317 itens, 168.614,600 t e 15,87% de frete.
-- NULLIF devolve NULL se o denominador for zero, em vez de gerar erro.
SELECT
    COUNT(*) AS itens_emitidos,
    SUM(quantidade_t) AS tonelagem_total,
    SUM(valor_produto_brl - desconto_brl) AS vendas_liquidas,
    SUM(custo_frete_brl) AS custo_frete,
    ROUND(
        100 * SUM(custo_frete_brl)
        / NULLIF(SUM(valor_produto_brl - desconto_brl), 0), 2
    ) AS percentual_frete
FROM public.vendas_industriais
WHERE situacao = 'Emitida';

-- 3. Evolução ao longo de 2024: 12 meses; janeiro = 15,92%.
-- O peso do frete é a divisão das somas, não a média dos percentuais por item.
SELECT
    DATE_TRUNC('month', data_emissao)::date AS inicio_mes,
    SUM(quantidade_t) AS tonelagem_total,
    SUM(valor_produto_brl - desconto_brl) AS vendas_liquidas,
    SUM(custo_frete_brl) AS custo_frete,
    ROUND(
        100 * SUM(custo_frete_brl)
        / NULLIF(SUM(valor_produto_brl - desconto_brl), 0), 2
    ) AS percentual_frete
FROM public.vendas_industriais
WHERE situacao = 'Emitida'
GROUP BY inicio_mes
ORDER BY inicio_mes;

-- 4. Diagnóstico: uma linha por combinação de região e modal.
-- No rodoviário, frete de R$ 44,67/t no Nordeste e R$ 36,58/t no Centro-Oeste.
SELECT
    regiao_destino AS regiao,
    modal,
    SUM(valor_produto_brl - desconto_brl) AS vendas_liquidas,
    SUM(custo_frete_brl) AS custo_frete,
    ROUND(
        100 * SUM(custo_frete_brl)
        / NULLIF(SUM(valor_produto_brl - desconto_brl), 0), 2
    ) AS percentual_frete,
    ROUND(SUM(custo_frete_brl) / NULLIF(SUM(quantidade_t), 0), 2) AS frete_por_tonelada,
    ROUND(
        SUM(valor_produto_brl - desconto_brl) / NULLIF(SUM(quantidade_t), 0), 2
    ) AS venda_liquida_por_tonelada
FROM public.vendas_industriais
WHERE situacao = 'Emitida'
GROUP BY regiao_destino, modal
ORDER BY percentual_frete DESC NULLS LAST, regiao, modal;
