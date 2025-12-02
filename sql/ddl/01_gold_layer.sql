-- =====================================================
-- GOLD LAYER - Modelo Dimensional
-- Case: Qualidade do Sinal e Valor dos Planos
-- =====================================================

-- =====================================================
-- DIM_TEMPO
-- =====================================================
CREATE TABLE gold.dim_tempo (
    sk_tempo INT PRIMARY KEY,
    data_completa DATE NOT NULL,
    ano INT NOT NULL,
    semestre INT NOT NULL,
    trimestre INT NOT NULL,
    mes INT NOT NULL,
    nome_mes VARCHAR(20) NOT NULL,
    dia INT NOT NULL,
    dia_semana INT NOT NULL,
    nome_dia_semana VARCHAR(20) NOT NULL,
    semana_ano INT NOT NULL,
    flag_feriado BOOLEAN DEFAULT FALSE,
    nome_feriado VARCHAR(100),
    flag_fim_semana BOOLEAN DEFAULT FALSE,
    flag_dia_util BOOLEAN DEFAULT TRUE,
    data_carga TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_dim_tempo_data ON gold.dim_tempo(data_completa);
CREATE INDEX idx_dim_tempo_ano_mes ON gold.dim_tempo(ano, mes);

-- =====================================================
-- DIM_CLIENTE
-- =====================================================
CREATE TABLE gold.dim_cliente (
    sk_cliente BIGINT PRIMARY KEY,
    id_cliente_natural VARCHAR(50) NOT NULL,
    cpf_cnpj VARCHAR(14),
    nome_cliente VARCHAR(200),
    tipo_pessoa VARCHAR(2) CHECK (tipo_pessoa IN ('PF', 'PJ')),
    data_nascimento DATE,
    genero VARCHAR(1) CHECK (genero IN ('M', 'F', 'O')),
    email VARCHAR(255),
    telefone_contato VARCHAR(20),
    segmento_cliente VARCHAR(50),
    classificacao_credito VARCHAR(20),
    score_credito INT CHECK (score_credito BETWEEN 0 AND 1000),
    data_inicio_relacionamento DATE,
    status_cliente VARCHAR(20) DEFAULT 'Ativo',
    flag_vip BOOLEAN DEFAULT FALSE,
    tempo_relacionamento_meses INT,
    data_inicio_vigencia DATE NOT NULL,
    data_fim_vigencia DATE,
    flag_registro_atual BOOLEAN DEFAULT TRUE,
    data_carga TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE UNIQUE INDEX idx_dim_cliente_natural ON gold.dim_cliente(id_cliente_natural, data_inicio_vigencia);
CREATE INDEX idx_dim_cliente_atual ON gold.dim_cliente(flag_registro_atual) WHERE flag_registro_atual = TRUE;
CREATE INDEX idx_dim_cliente_status ON gold.dim_cliente(status_cliente);

-- =====================================================
-- DIM_PLANO
-- =====================================================
CREATE TABLE gold.dim_plano (
    sk_plano BIGINT PRIMARY KEY,
    id_plano_natural VARCHAR(50) NOT NULL,
    nome_plano VARCHAR(200) NOT NULL,
    tipo_plano VARCHAR(50) CHECK (tipo_plano IN ('Pós-pago', 'Pré-pago', 'Controle')),
    categoria_plano VARCHAR(50) CHECK (categoria_plano IN ('Individual', 'Família', 'Empresarial')),
    tecnologia_principal VARCHAR(10) CHECK (tecnologia_principal IN ('3G', '4G', '5G')),
    franquia_dados_gb DECIMAL(8,2),
    franquia_voz_minutos INT,
    franquia_sms INT,
    valor_plano DECIMAL(10,2) NOT NULL,
    flag_dados_ilimitados BOOLEAN DEFAULT FALSE,
    flag_voz_ilimitada BOOLEAN DEFAULT FALSE,
    flag_roaming_internacional BOOLEAN DEFAULT FALSE,
    beneficios_adicionais TEXT,
    data_lancamento DATE,
    data_descontinuacao DATE,
    status_plano VARCHAR(20) DEFAULT 'Ativo',
    data_inicio_vigencia DATE NOT NULL,
    data_fim_vigencia DATE,
    flag_registro_atual BOOLEAN DEFAULT TRUE,
    data_carga TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE UNIQUE INDEX idx_dim_plano_natural ON gold.dim_plano(id_plano_natural, data_inicio_vigencia);
CREATE INDEX idx_dim_plano_atual ON gold.dim_plano(flag_registro_atual) WHERE flag_registro_atual = TRUE;
CREATE INDEX idx_dim_plano_tipo ON gold.dim_plano(tipo_plano, categoria_plano);

-- =====================================================
-- DIM_LOCALIDADE
-- =====================================================
CREATE TABLE gold.dim_localidade (
    sk_localidade BIGINT PRIMARY KEY,
    id_celula VARCHAR(50) NOT NULL,
    nome_celula VARCHAR(100),
    tecnologia_celula VARCHAR(10) CHECK (tecnologia_celula IN ('3G', '4G', '5G')),
    latitude DECIMAL(10,8),
    longitude DECIMAL(11,8),
    cep VARCHAR(8),
    logradouro VARCHAR(255),
    bairro VARCHAR(100),
    cidade VARCHAR(100) NOT NULL,
    uf VARCHAR(2) NOT NULL,
    regiao VARCHAR(20) CHECK (regiao IN ('Norte', 'Sul', 'Leste', 'Oeste', 'Centro')),
    ddd VARCHAR(2),
    tipo_localidade VARCHAR(50) CHECK (tipo_localidade IN ('Urbana', 'Rural', 'Industrial')),
    densidade_populacional VARCHAR(20) CHECK (densidade_populacional IN ('Alta', 'Média', 'Baixa')),
    status_celula VARCHAR(20) DEFAULT 'Ativa',
    capacidade_celula INT,
    data_ativacao DATE,
    data_carga TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE UNIQUE INDEX idx_dim_localidade_celula ON gold.dim_localidade(id_celula);
CREATE INDEX idx_dim_localidade_geo ON gold.dim_localidade(uf, cidade);
CREATE INDEX idx_dim_localidade_tecnologia ON gold.dim_localidade(tecnologia_celula);

-- =====================================================
-- FATO_QUALIDADE_SINAL_VALOR_PLANO
-- =====================================================
CREATE TABLE gold.fato_qualidade_sinal_valor_plano (
    sk_fato BIGINT PRIMARY KEY,
    sk_cliente BIGINT NOT NULL,
    sk_plano BIGINT NOT NULL,
    sk_localidade BIGINT NOT NULL,
    sk_tempo INT NOT NULL,
    id_evento_negocio VARCHAR(50) NOT NULL,
    
    -- Métricas de Qualidade de Sinal
    qualidade_media_sinal_dbm DECIMAL(5,2),
    percentual_cobertura_4g DECIMAL(5,2),
    percentual_cobertura_5g DECIMAL(5,2),
    latencia_media_ms DECIMAL(8,2),
    velocidade_download_mbps DECIMAL(10,2),
    velocidade_upload_mbps DECIMAL(10,2),
    
    -- Métricas de Voz
    qtd_chamadas_queda INT DEFAULT 0,
    qtd_total_chamadas INT DEFAULT 0,
    taxa_sucesso_chamadas DECIMAL(5,2),
    
    -- Métricas de Plano e Consumo
    valor_plano_contratado DECIMAL(10,2),
    valor_franquia_dados_gb DECIMAL(8,2),
    consumo_dados_gb DECIMAL(10,2),
    percentual_uso_franquia DECIMAL(5,2),
    
    -- Métricas Financeiras
    receita_gerada DECIMAL(10,2),
    
    -- Métricas de Satisfação e Risco
    qtd_reclamacoes INT DEFAULT 0,
    satisfacao_cliente_nps INT CHECK (satisfacao_cliente_nps BETWEEN -100 AND 100),
    churn_risk_score DECIMAL(5,2) CHECK (churn_risk_score BETWEEN 0 AND 100),
    
    -- Controle Temporal
    data_inicio_periodo DATE NOT NULL,
    data_fim_periodo DATE NOT NULL,
    data_carga TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    versao_carga INT DEFAULT 1,
    
    -- Foreign Keys
    CONSTRAINT fk_fato_cliente FOREIGN KEY (sk_cliente) REFERENCES gold.dim_cliente(sk_cliente),
    CONSTRAINT fk_fato_plano FOREIGN KEY (sk_plano) REFERENCES gold.dim_plano(sk_plano),
    CONSTRAINT fk_fato_localidade FOREIGN KEY (sk_localidade) REFERENCES gold.dim_localidade(sk_localidade),
    CONSTRAINT fk_fato_tempo FOREIGN KEY (sk_tempo) REFERENCES gold.dim_tempo(sk_tempo)
) PARTITION BY RANGE (data_inicio_periodo);

-- Índices para performance
CREATE INDEX idx_fato_cliente ON gold.fato_qualidade_sinal_valor_plano(sk_cliente);
CREATE INDEX idx_fato_plano ON gold.fato_qualidade_sinal_valor_plano(sk_plano);
CREATE INDEX idx_fato_localidade ON gold.fato_qualidade_sinal_valor_plano(sk_localidade);
CREATE INDEX idx_fato_tempo ON gold.fato_qualidade_sinal_valor_plano(sk_tempo);
CREATE INDEX idx_fato_composto ON gold.fato_qualidade_sinal_valor_plano(sk_cliente, sk_tempo, sk_plano);
CREATE INDEX idx_fato_periodo ON gold.fato_qualidade_sinal_valor_plano(data_inicio_periodo, data_fim_periodo);

-- Partições (exemplo para 2025-2026)
CREATE TABLE gold.fato_qualidade_sinal_valor_plano_2025_01 
    PARTITION OF gold.fato_qualidade_sinal_valor_plano
    FOR VALUES FROM ('2025-01-01') TO ('2025-02-01');

CREATE TABLE gold.fato_qualidade_sinal_valor_plano_2025_02 
    PARTITION OF gold.fato_qualidade_sinal_valor_plano
    FOR VALUES FROM ('2025-02-01') TO ('2025-03-01');

-- ... (criar partições conforme necessário)

-- =====================================================
-- Views Analíticas
-- =====================================================

-- View: Análise de Qualidade por Cliente
CREATE OR REPLACE VIEW gold.vw_qualidade_por_cliente AS
SELECT 
    c.nome_cliente,
    c.segmento_cliente,
    p.nome_plano,
    l.cidade,
    l.uf,
    t.ano,
    t.mes,
    AVG(f.qualidade_media_sinal_dbm) AS qualidade_media_sinal,
    AVG(f.velocidade_download_mbps) AS velocidade_download_media,
    AVG(f.taxa_sucesso_chamadas) AS taxa_sucesso_media,
    SUM(f.qtd_reclamacoes) AS total_reclamacoes,
    AVG(f.satisfacao_cliente_nps) AS nps_medio
FROM gold.fato_qualidade_sinal_valor_plano f
INNER JOIN gold.dim_cliente c ON f.sk_cliente = c.sk_cliente AND c.flag_registro_atual = TRUE
INNER JOIN gold.dim_plano p ON f.sk_plano = p.sk_plano AND p.flag_registro_atual = TRUE
INNER JOIN gold.dim_localidade l ON f.sk_localidade = l.sk_localidade
INNER JOIN gold.dim_tempo t ON f.sk_tempo = t.sk_tempo
GROUP BY c.nome_cliente, c.segmento_cliente, p.nome_plano, l.cidade, l.uf, t.ano, t.mes;

-- View: Análise de Valor x Qualidade
CREATE OR REPLACE VIEW gold.vw_valor_qualidade_plano AS
SELECT 
    p.nome_plano,
    p.tipo_plano,
    p.valor_plano,
    AVG(f.qualidade_media_sinal_dbm) AS qualidade_media,
    AVG(f.percentual_uso_franquia) AS uso_medio_franquia,
    AVG(f.satisfacao_cliente_nps) AS nps_medio,
    AVG(f.churn_risk_score) AS risco_churn_medio,
    COUNT(DISTINCT f.sk_cliente) AS total_clientes
FROM gold.fato_qualidade_sinal_valor_plano f
INNER JOIN gold.dim_plano p ON f.sk_plano = p.sk_plano AND p.flag_registro_atual = TRUE
GROUP BY p.nome_plano, p.tipo_plano, p.valor_plano;

-- View: Qualidade por Região
CREATE OR REPLACE VIEW gold.vw_qualidade_por_regiao AS
SELECT 
    l.regiao,
    l.uf,
    l.cidade,
    l.tecnologia_celula,
    AVG(f.qualidade_media_sinal_dbm) AS qualidade_media_sinal,
    AVG(f.velocidade_download_mbps) AS velocidade_download_media,
    AVG(f.latencia_media_ms) AS latencia_media,
    SUM(f.qtd_chamadas_queda) AS total_chamadas_queda,
    SUM(f.qtd_total_chamadas) AS total_chamadas
FROM gold.fato_qualidade_sinal_valor_plano f
INNER JOIN gold.dim_localidade l ON f.sk_localidade = l.sk_localidade
GROUP BY l.regiao, l.uf, l.cidade, l.tecnologia_celula;

-- =====================================================
-- Comentários das Tabelas
-- =====================================================
COMMENT ON TABLE gold.dim_tempo IS 'Dimensão de tempo com granularidade diária';
COMMENT ON TABLE gold.dim_cliente IS 'Dimensão de clientes com histórico (SCD Tipo 2)';
COMMENT ON TABLE gold.dim_plano IS 'Dimensão de planos comerciais com histórico (SCD Tipo 2)';
COMMENT ON TABLE gold.dim_localidade IS 'Dimensão geográfica com informações de células de rede';
COMMENT ON TABLE gold.fato_qualidade_sinal_valor_plano IS 'Fato principal com métricas de qualidade de sinal e valor dos planos';
