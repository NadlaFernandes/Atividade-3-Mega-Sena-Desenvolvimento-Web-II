-- 1. Limpa o ambiente
DROP TABLE IF EXISTS megasena CASCADE;
DROP TABLE IF EXISTS megasena_temp_bruta CASCADE;

-- 2. Cria uma tabela de uma única coluna para ler a linha inteira do CSV
CREATE TABLE megasena_temp_bruta (
    linha_completa TEXT
);

-- 3. Importação (Lemos cada linha do CSV como um único texto para evitar erro de delimitador)
COPY megasena_temp_bruta
FROM '/docker-entrypoint-initdb.d/Mega-Sena.csv'
WITH (
    FORMAT text,
    ENCODING 'UTF8'
);

-- Remover o cabeçalho
DELETE FROM megasena_temp_bruta WHERE linha_completa LIKE 'Concurso%';

-- 4. Cria a tabela definitiva
CREATE TABLE megasena (
    concurso INTEGER PRIMARY KEY,
    data_do_sorteio DATE,
    bola1 INTEGER,
    bola2 INTEGER,
    bola3 INTEGER,
    bola4 INTEGER,
    bola5 INTEGER,
    bola6 INTEGER,
    ganhadores_6_acertos INTEGER,
    cidade_uf VARCHAR(510),
    rateio_6_acertos NUMERIC,
    ganhadores_5_acertos INTEGER,
    rateio_5_acertos NUMERIC,
    ganhadores_4_acertos INTEGER,
    rateio_4_acertos NUMERIC,
    acumulado_6_acertos NUMERIC,
    arrecadacao_total NUMERIC,
    estimativa_premio NUMERIC,
    acumulado_sorteio_especial_mega_da_virada NUMERIC,
    observacao VARCHAR(255)
);

-- 5. Transferência Robusta (Trata vírgulas extras em cidades e limpa caracteres especiais)
INSERT INTO megasena
SELECT 
    CAST(NULLIF(REGEXP_REPLACE(split_part(linha, ',', 1), '[^0-9]', '', 'g'), '') AS INTEGER),
    to_date(TRIM(BOTH '"' FROM split_part(linha, ',', 2)), 'DD/MM/YYYY'),
    CAST(NULLIF(REGEXP_REPLACE(split_part(linha, ',', 3), '[^0-9]', '', 'g'), '') AS INTEGER),
    CAST(NULLIF(REGEXP_REPLACE(split_part(linha, ',', 4), '[^0-9]', '', 'g'), '') AS INTEGER),
    CAST(NULLIF(REGEXP_REPLACE(split_part(linha, ',', 5), '[^0-9]', '', 'g'), '') AS INTEGER),
    CAST(NULLIF(REGEXP_REPLACE(split_part(linha, ',', 6), '[^0-9]', '', 'g'), '') AS INTEGER),
    CAST(NULLIF(REGEXP_REPLACE(split_part(linha, ',', 7), '[^0-9]', '', 'g'), '') AS INTEGER),
    CAST(NULLIF(REGEXP_REPLACE(split_part(linha, ',', 8), '[^0-9]', '', 'g'), '') AS INTEGER),
    CAST(NULLIF(REGEXP_REPLACE(split_part(linha, ',', 9), '[^0-9]', '', 'g'), '') AS INTEGER),
    
    -- Ajuste para Cidade/UF (Se a coluna 11 tiver o estado, concatena com a 10)
    CASE 
        WHEN split_part(linha, ',', 11) ILIKE '%SP%' OR split_part(linha, ',', 11) ILIKE '%RJ%' 
        THEN TRIM(BOTH '"' FROM (split_part(linha, ',', 10) || ',' || split_part(linha, ',', 11)))
        ELSE TRIM(BOTH '"' FROM split_part(linha, ',', 10))
    END,

    -- Lógica Dinâmica para os valores numéricos: se pulou uma coluna na cidade, pula aqui também
    CAST(NULLIF(REGEXP_REPLACE(CASE WHEN split_part(linha, ',', 11) ~ '[a-zA-Z]' THEN split_part(linha, ',', 12) ELSE split_part(linha, ',', 11) END, '[^0-9,]', '', 'g'), '') AS NUMERIC),
    CAST(NULLIF(REGEXP_REPLACE(CASE WHEN split_part(linha, ',', 11) ~ '[a-zA-Z]' THEN split_part(linha, ',', 13) ELSE split_part(linha, ',', 12) END, '[^0-9]', '', 'g'), '') AS INTEGER),
    CAST(NULLIF(REGEXP_REPLACE(CASE WHEN split_part(linha, ',', 11) ~ '[a-zA-Z]' THEN split_part(linha, ',', 14) ELSE split_part(linha, ',', 13) END, '[^0-9,]', '', 'g'), '') AS NUMERIC),
    CAST(NULLIF(REGEXP_REPLACE(CASE WHEN split_part(linha, ',', 11) ~ '[a-zA-Z]' THEN split_part(linha, ',', 15) ELSE split_part(linha, ',', 14) END, '[^0-9]', '', 'g'), '') AS INTEGER),
    CAST(NULLIF(REGEXP_REPLACE(CASE WHEN split_part(linha, ',', 11) ~ '[a-zA-Z]' THEN split_part(linha, ',', 16) ELSE split_part(linha, ',', 15) END, '[^0-9,]', '', 'g'), '') AS NUMERIC),
    CAST(NULLIF(REGEXP_REPLACE(CASE WHEN split_part(linha, ',', 11) ~ '[a-zA-Z]' THEN split_part(linha, ',', 17) ELSE split_part(linha, ',', 16) END, '[^0-9,]', '', 'g'), '') AS NUMERIC),
    CAST(NULLIF(REGEXP_REPLACE(CASE WHEN split_part(linha, ',', 11) ~ '[a-zA-Z]' THEN split_part(linha, ',', 18) ELSE split_part(linha, ',', 17) END, '[^0-9,]', '', 'g'), '') AS NUMERIC),
    CAST(NULLIF(REGEXP_REPLACE(CASE WHEN split_part(linha, ',', 11) ~ '[a-zA-Z]' THEN split_part(linha, ',', 19) ELSE split_part(linha, ',', 18) END, '[^0-9,]', '', 'g'), '') AS NUMERIC),
    CAST(NULLIF(REGEXP_REPLACE(CASE WHEN split_part(linha, ',', 11) ~ '[a-zA-Z]' THEN split_part(linha, ',', 20) ELSE split_part(linha, ',', 19) END, '[^0-9,]', '', 'g'), '') AS NUMERIC),
    LEFT(CASE WHEN split_part(linha, ',', 11) ~ '[a-zA-Z]' THEN split_part(linha, ',', 21) ELSE split_part(linha, ',', 20) END, 255)
FROM (SELECT linha_completa as linha FROM megasena_temp_bruta) sub;

-- Limpeza
DROP TABLE megasena_temp_bruta;