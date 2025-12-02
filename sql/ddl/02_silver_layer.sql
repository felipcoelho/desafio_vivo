-- =====================================================
-- SILVER LAYER - Dados Curados
-- Case: Qualidade do Sinal e Valor dos Planos
-- =====================================================

-- =====================================================
-- SLV_CLIENTE_UNIFICADO
-- =====================================================
CREATE TABLE silver.slv_cliente_unificado (
    id_cliente VARCHAR(50) PRIMARY KEY,
    cpf_cnpj VARCHAR(14) NOT NULL,
    nome_completo VARCHAR(200),
    tipo_pessoa VARCHAR(2) CHECK (tipo_pessoa IN ('PF', 'PJ')),
    data_nascimento DATE,
    genero VARCHAR(1) CHECK (genero IN ('M', 'F', 'O')),
    email_principal VARCHAR(255),
    telefone_principal VARCHAR(20),
    cep VARCHAR(8),
    endereco_completo TEXT,
    cidade VARCHAR(100),
    uf VARCHAR(2),
    segmento VARCHAR(50),
    score_credito INT CHECK (score_credito BETWEEN 0 AND 1000),
    classificacao_credito VARCHAR(20),
    data_cadastro DATE,
    status VARCHAR(20) DEFAULT 'Ativo',
    origem_dados VARCHAR(100),
    data_ultima_atualizacao TIMESTAMP,
    data_carga TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    hash_registro VARCHAR(64) NOT NULL
);

CREATE INDEX idx_slv_cliente_cpf ON silver.slv_cliente_unificado(cpf_cnpj);
CREATE INDEX idx_slv_cliente_status ON silver.slv_cliente_unificado(status);
CREATE INDEX idx_slv_cliente_segmento ON silver.slv_cliente_unificado(segmento);
CREATE INDEX idx_slv_cliente_hash ON silver.slv_cliente_unificado(hash_registro);

-- =====================================================
-- SLV_EVENTO_REDE
-- =====================================================
CREATE TABLE silver.slv_evento_rede (
    id_evento VARCHAR(50) PRIMARY KEY,
    id_cliente VARCHAR(50) NOT NULL,
    id_linha VARCHAR(20) NOT NULL,
    id_celula VARCHAR(50) NOT NULL,
    timestamp_evento TIMESTAMP NOT NULL,
    tipo_evento VARCHAR(50) NOT NULL,
    tecnologia VARCHAR(10) CHECK (tecnologia IN ('3G', '4G', '5G')),
    intensidade_sinal_dbm DECIMAL(5,2),
    qualidade_sinal VARCHAR(20) CHECK (qualidade_sinal IN ('Excelente', 'Bom', 'Regular', 'Ruim')),
    latencia_ms DECIMAL(8,2),
    velocidade_download_mbps DECIMAL(10,2),
    velocidade_upload_mbps DECIMAL(10,2),
    tipo_conexao VARCHAR(20) CHECK (tipo_conexao IN ('Voz', 'Dados', 'SMS')),
    duracao_segundos INT,
    volume_dados_mb DECIMAL(10,2),
    status_chamada VARCHAR(20) CHECK (status_chamada IN ('Sucesso', 'Queda', 'Falha')),
    motivo_falha VARCHAR(100),
    latitude DECIMAL(10,8),
    longitude DECIMAL(11,8),
    data_particao DATE NOT NULL,
    data_carga TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    CONSTRAINT fk_slv_evento_cliente FOREIGN KEY (id_cliente) 
        REFERENCES silver.slv_cliente_unificado(id_cliente)
) PARTITION BY RANGE (data_particao);

-- Índices
CREATE INDEX idx_slv_evento_cliente ON silver.slv_evento_rede(id_cliente);
CREATE INDEX idx_slv_evento_linha ON silver.slv_evento_rede(id_linha);
CREATE INDEX idx_slv_evento_celula ON silver.slv_evento_rede(id_celula);
CREATE INDEX idx_slv_evento_timestamp ON silver.slv_evento_rede(timestamp_evento);
CREATE INDEX idx_slv_evento_tipo ON silver.slv_evento_rede(tipo_evento, tecnologia);
CREATE INDEX idx_slv_evento_status ON silver.slv_evento_rede(status_chamada);

-- Partições diárias (exemplo para Dezembro/2025)
CREATE TABLE silver.slv_evento_rede_2025_12_01 
    PARTITION OF silver.slv_evento_rede
    FOR VALUES FROM ('2025-12-01') TO ('2025-12-02');

CREATE TABLE silver.slv_evento_rede_2025_12_02 
    PARTITION OF silver.slv_evento_rede
    FOR VALUES FROM ('2025-12-02') TO ('2025-12-03');

-- ... (criar partições conforme necessário)

-- =====================================================
-- SLV_CONTRATO_FINANCEIRO
-- =====================================================
CREATE TABLE silver.slv_contrato_financeiro (
    id_contrato VARCHAR(50) PRIMARY KEY,
    id_cliente VARCHAR(50) NOT NULL,
    id_linha VARCHAR(20) NOT NULL,
    id_plano VARCHAR(50) NOT NULL,
    data_ativacao DATE NOT NULL,
    data_cancelamento DATE,
    status_contrato VARCHAR(20) CHECK (status_contrato IN ('Ativo', 'Cancelado', 'Suspenso')),
    valor_plano DECIMAL(10,2) NOT NULL,
    valor_franquia_dados DECIMAL(8,2),
    dia_vencimento INT CHECK (dia_vencimento BETWEEN 1 AND 31),
    forma_pagamento VARCHAR(50),
    valor_fatura_atual DECIMAL(10,2),
    valor_fatura_anterior DECIMAL(10,2),
    status_pagamento VARCHAR(20) CHECK (status_pagamento IN ('Pago', 'Pendente', 'Atrasado')),
    dias_atraso INT DEFAULT 0,
    qtd_faturas_atrasadas INT DEFAULT 0,
    valor_total_devido DECIMAL(10,2),
    data_ultima_fatura DATE,
    data_carga TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    CONSTRAINT fk_slv_contrato_cliente FOREIGN KEY (id_cliente) 
        REFERENCES silver.slv_cliente_unificado(id_cliente)
) PARTITION BY RANGE (data_ativacao);

-- Índices
CREATE INDEX idx_slv_contrato_cliente ON silver.slv_contrato_financeiro(id_cliente);
CREATE INDEX idx_slv_contrato_linha ON silver.slv_contrato_financeiro(id_linha);
CREATE INDEX idx_slv_contrato_plano ON silver.slv_contrato_financeiro(id_plano);
CREATE INDEX idx_slv_contrato_status ON silver.slv_contrato_financeiro(status_contrato);
CREATE INDEX idx_slv_contrato_pagamento ON silver.slv_contrato_financeiro(status_pagamento);
CREATE INDEX idx_slv_contrato_ativacao ON silver.slv_contrato_financeiro(data_ativacao);

-- Partições mensais (exemplo para 2025)
CREATE TABLE silver.slv_contrato_financeiro_2025_01 
    PARTITION OF silver.slv_contrato_financeiro
    FOR VALUES FROM ('2025-01-01') TO ('2025-02-01');

CREATE TABLE silver.slv_contrato_financeiro_2025_02 
    PARTITION OF silver.slv_contrato_financeiro
    FOR VALUES FROM ('2025-02-01') TO ('2025-03-01');

-- ... (criar partições conforme necessário)

-- =====================================================
-- SLV_PLANO
-- =====================================================
CREATE TABLE silver.slv_plano (
    id_plano VARCHAR(50) PRIMARY KEY,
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
    data_carga TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    hash_registro VARCHAR(64) NOT NULL
);

CREATE INDEX idx_slv_plano_tipo ON silver.slv_plano(tipo_plano, categoria_plano);
CREATE INDEX idx_slv_plano_status ON silver.slv_plano(status_plano);
CREATE INDEX idx_slv_plano_tecnologia ON silver.slv_plano(tecnologia_principal);

-- =====================================================
-- SLV_CELULA_REDE
-- =====================================================
CREATE TABLE silver.slv_celula_rede (
    id_celula VARCHAR(50) PRIMARY KEY,
    nome_celula VARCHAR(100),
    tecnologia VARCHAR(10) CHECK (tecnologia IN ('3G', '4G', '5G')),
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
    capacidade_usuarios INT,
    data_ativacao DATE,
    data_desativacao DATE,
    data_carga TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    hash_registro VARCHAR(64) NOT NULL
);

CREATE INDEX idx_slv_celula_geo ON silver.slv_celula_rede(uf, cidade);
CREATE INDEX idx_slv_celula_tecnologia ON silver.slv_celula_rede(tecnologia);
CREATE INDEX idx_slv_celula_status ON silver.slv_celula_rede(status_celula);
CREATE INDEX idx_slv_celula_coordenadas ON silver.slv_celula_rede(latitude, longitude);

-- =====================================================
-- SLV_RECLAMACAO
-- =====================================================
CREATE TABLE silver.slv_reclamacao (
    id_reclamacao VARCHAR(50) PRIMARY KEY,
    id_cliente VARCHAR(50) NOT NULL,
    id_linha VARCHAR(20),
    data_abertura TIMESTAMP NOT NULL,
    data_fechamento TIMESTAMP,
    tipo_reclamacao VARCHAR(100) NOT NULL,
    categoria VARCHAR(50) CHECK (categoria IN ('Qualidade Sinal', 'Faturamento', 'Atendimento', 'Serviço', 'Outro')),
    descricao TEXT,
    status VARCHAR(20) CHECK (status IN ('Aberta', 'Em Análise', 'Resolvida', 'Fechada')),
    canal_origem VARCHAR(50) CHECK (canal_origem IN ('App', 'Call Center', 'Loja', 'Site', 'Chat')),
    prioridade VARCHAR(20) CHECK (prioridade IN ('Baixa', 'Média', 'Alta', 'Crítica')),
    tempo_resolucao_horas INT,
    avaliacao_resolucao INT CHECK (avaliacao_resolucao BETWEEN 1 AND 5),
    data_carga TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    CONSTRAINT fk_slv_reclamacao_cliente FOREIGN KEY (id_cliente) 
        REFERENCES silver.slv_cliente_unificado(id_cliente)
);

CREATE INDEX idx_slv_reclamacao_cliente ON silver.slv_reclamacao(id_cliente);
CREATE INDEX idx_slv_reclamacao_linha ON silver.slv_reclamacao(id_linha);
CREATE INDEX idx_slv_reclamacao_data ON silver.slv_reclamacao(data_abertura);
CREATE INDEX idx_slv_reclamacao_tipo ON silver.slv_reclamacao(tipo_reclamacao, categoria);
CREATE INDEX idx_slv_reclamacao_status ON silver.slv_reclamacao(status);

-- =====================================================
-- Views Úteis
-- =====================================================

-- View: Resumo de Eventos por Cliente
CREATE OR REPLACE VIEW silver.vw_resumo_eventos_cliente AS
SELECT 
    e.id_cliente,
    c.nome_completo,
    COUNT(*) AS total_eventos,
    COUNT(CASE WHEN e.tipo_conexao = 'Voz' THEN 1 END) AS total_chamadas,
    COUNT(CASE WHEN e.status_chamada = 'Queda' THEN 1 END) AS chamadas_queda,
    AVG(e.intensidade_sinal_dbm) AS sinal_medio_dbm,
    AVG(e.velocidade_download_mbps) AS download_medio_mbps,
    SUM(e.volume_dados_mb) / 1024.0 AS total_dados_gb
FROM silver.slv_evento_rede e
INNER JOIN silver.slv_cliente_unificado c ON e.id_cliente = c.id_cliente
GROUP BY e.id_cliente, c.nome_completo;

-- View: Contratos Ativos com Indicadores
CREATE OR REPLACE VIEW silver.vw_contratos_ativos AS
SELECT 
    cf.id_contrato,
    cf.id_cliente,
    c.nome_completo,
    cf.id_plano,
    p.nome_plano,
    cf.valor_plano,
    cf.status_contrato,
    cf.status_pagamento,
    cf.dias_atraso,
    cf.qtd_faturas_atrasadas,
    cf.valor_total_devido,
    CASE 
        WHEN cf.qtd_faturas_atrasadas >= 3 THEN 'Alto'
        WHEN cf.qtd_faturas_atrasadas = 2 THEN 'Médio'
        WHEN cf.qtd_faturas_atrasadas = 1 THEN 'Baixo'
        ELSE 'Sem Risco'
    END AS risco_inadimplencia
FROM silver.slv_contrato_financeiro cf
INNER JOIN silver.slv_cliente_unificado c ON cf.id_cliente = c.id_cliente
INNER JOIN silver.slv_plano p ON cf.id_plano = p.id_plano
WHERE cf.status_contrato = 'Ativo';

-- =====================================================
-- Comentários das Tabelas
-- =====================================================
COMMENT ON TABLE silver.slv_cliente_unificado IS 'Visão unificada de clientes a partir de múltiplas fontes';
COMMENT ON TABLE silver.slv_evento_rede IS 'Eventos de rede processados e enriquecidos';
COMMENT ON TABLE silver.slv_contrato_financeiro IS 'Contratos e informações financeiras consolidadas';
COMMENT ON TABLE silver.slv_plano IS 'Catálogo de planos comerciais';
COMMENT ON TABLE silver.slv_celula_rede IS 'Informações de células de rede';
COMMENT ON TABLE silver.slv_reclamacao IS 'Reclamações de clientes processadas';
