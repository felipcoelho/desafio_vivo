-- =====================================================
-- METADADOS - Estrutura de Metadados
-- Case: Qualidade do Sinal e Valor dos Planos
-- =====================================================

-- Schema para metadados
CREATE SCHEMA IF NOT EXISTS metadata;

-- =====================================================
-- META_ENTIDADE
-- =====================================================
CREATE TABLE metadata.meta_entidade (
    id_entidade VARCHAR(100) PRIMARY KEY,
    nome_entidade VARCHAR(100) NOT NULL,
    nome_negocio VARCHAR(200) NOT NULL,
    descricao TEXT,
    dominio VARCHAR(100) NOT NULL,
    subdominio VARCHAR(100),
    camada VARCHAR(20) CHECK (camada IN ('Bronze', 'Silver', 'Gold', 'Staging')),
    schema_database VARCHAR(100),
    tipo_entidade VARCHAR(50) CHECK (tipo_entidade IN ('Table', 'View', 'Materialized View', 'External Table')),
    proprietario_dados VARCHAR(200),
    steward_dados VARCHAR(200),
    classificacao_dados VARCHAR(50) CHECK (classificacao_dados IN ('Público', 'Interno', 'Confidencial', 'PII', 'PII Sensível')),
    frequencia_atualizacao VARCHAR(50),
    periodo_retencao VARCHAR(100),
    fonte_origem VARCHAR(200),
    data_criacao DATE DEFAULT CURRENT_DATE,
    data_ultima_alteracao DATE,
    versao_atual INT DEFAULT 1,
    status VARCHAR(20) CHECK (status IN ('Ativo', 'Deprecated', 'Descontinuado')) DEFAULT 'Ativo',
    tags TEXT,
    documentacao_url VARCHAR(500),
    data_registro TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    usuario_registro VARCHAR(100)
);

CREATE INDEX idx_meta_entidade_dominio ON metadata.meta_entidade(dominio, subdominio);
CREATE INDEX idx_meta_entidade_camada ON metadata.meta_entidade(camada);
CREATE INDEX idx_meta_entidade_status ON metadata.meta_entidade(status);

-- =====================================================
-- META_ATRIBUTO
-- =====================================================
CREATE TABLE metadata.meta_atributo (
    id_atributo VARCHAR(100) PRIMARY KEY,
    id_entidade VARCHAR(100) NOT NULL,
    nome_atributo VARCHAR(100) NOT NULL,
    nome_negocio VARCHAR(200),
    descricao TEXT,
    tipo_dado_tecnico VARCHAR(50) NOT NULL,
    tamanho VARCHAR(20),
    tipo_dado_negocio VARCHAR(50) CHECK (tipo_dado_negocio IN ('Identificador', 'Métrica', 'Dimensão', 'Atributo', 'Flag')),
    obrigatorio BOOLEAN DEFAULT FALSE,
    chave_primaria BOOLEAN DEFAULT FALSE,
    chave_estrangeira BOOLEAN DEFAULT FALSE,
    entidade_referenciada VARCHAR(100),
    classificacao_dados VARCHAR(50) CHECK (classificacao_dados IN ('Público', 'Interno', 'Confidencial', 'PII', 'PII Sensível')),
    formato_padrao VARCHAR(100),
    dominio_valores TEXT,
    valor_padrao VARCHAR(100),
    mascara_exibicao VARCHAR(100),
    regras_validacao TEXT,
    origem_dado VARCHAR(200),
    transformacoes TEXT,
    versao_inicio INT DEFAULT 1,
    versao_fim INT,
    status VARCHAR(20) CHECK (status IN ('Ativo', 'Deprecated', 'Descontinuado')) DEFAULT 'Ativo',
    tags TEXT,
    data_registro TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    CONSTRAINT fk_meta_atributo_entidade FOREIGN KEY (id_entidade) 
        REFERENCES metadata.meta_entidade(id_entidade)
);

CREATE INDEX idx_meta_atributo_entidade ON metadata.meta_atributo(id_entidade);
CREATE INDEX idx_meta_atributo_tipo ON metadata.meta_atributo(tipo_dado_negocio);
CREATE INDEX idx_meta_atributo_classificacao ON metadata.meta_atributo(classificacao_dados);
CREATE INDEX idx_meta_atributo_status ON metadata.meta_atributo(status);

-- =====================================================
-- META_LINHAGEM
-- =====================================================
CREATE TABLE metadata.meta_linhagem (
    id_linhagem BIGSERIAL PRIMARY KEY,
    id_entidade_origem VARCHAR(100) NOT NULL,
    id_atributo_origem VARCHAR(100),
    id_entidade_destino VARCHAR(100) NOT NULL,
    id_atributo_destino VARCHAR(100),
    tipo_transformacao VARCHAR(50) CHECK (tipo_transformacao IN ('Cópia', 'Agregação', 'Cálculo', 'Lookup', 'Join', 'Filter', 'Union')),
    descricao_transformacao TEXT,
    regra_negocio TEXT,
    formula_calculo TEXT,
    pipeline VARCHAR(200),
    ferramenta VARCHAR(100),
    frequencia_execucao VARCHAR(50),
    ordem_execucao INT,
    dependencias TEXT,
    data_criacao DATE DEFAULT CURRENT_DATE,
    data_ultima_execucao TIMESTAMP,
    versao INT DEFAULT 1,
    status VARCHAR(20) CHECK (status IN ('Ativo', 'Inativo')) DEFAULT 'Ativo',
    
    CONSTRAINT fk_linhagem_entidade_origem FOREIGN KEY (id_entidade_origem) 
        REFERENCES metadata.meta_entidade(id_entidade),
    CONSTRAINT fk_linhagem_entidade_destino FOREIGN KEY (id_entidade_destino) 
        REFERENCES metadata.meta_entidade(id_entidade)
);

CREATE INDEX idx_meta_linhagem_origem ON metadata.meta_linhagem(id_entidade_origem);
CREATE INDEX idx_meta_linhagem_destino ON metadata.meta_linhagem(id_entidade_destino);
CREATE INDEX idx_meta_linhagem_pipeline ON metadata.meta_linhagem(pipeline);

-- =====================================================
-- META_QUALIDADE
-- =====================================================
CREATE TABLE metadata.meta_qualidade (
    id_regra_qualidade BIGSERIAL PRIMARY KEY,
    id_entidade VARCHAR(100) NOT NULL,
    id_atributo VARCHAR(100),
    nome_regra VARCHAR(200) NOT NULL,
    descricao_regra TEXT,
    dimensao_qualidade VARCHAR(50) CHECK (dimensao_qualidade IN ('Completude', 'Acurácia', 'Consistência', 'Validade', 'Unicidade', 'Temporalidade')),
    tipo_validacao VARCHAR(50) CHECK (tipo_validacao IN ('Not Null', 'Range', 'Format', 'Referencial', 'Duplicidade', 'Custom')),
    expressao_validacao TEXT NOT NULL,
    valor_esperado VARCHAR(100),
    nivel_critico VARCHAR(20) CHECK (nivel_critico IN ('Crítico', 'Alto', 'Médio', 'Baixo')),
    acao_falha VARCHAR(50) CHECK (acao_falha IN ('Rejeitar', 'Alertar', 'Quarentena', 'Log')),
    proprietario_regra VARCHAR(200),
    frequencia_execucao VARCHAR(50),
    data_criacao DATE DEFAULT CURRENT_DATE,
    data_ativacao DATE,
    data_desativacao DATE,
    versao INT DEFAULT 1,
    status VARCHAR(20) CHECK (status IN ('Ativa', 'Inativa', 'Em Teste')) DEFAULT 'Ativa',
    
    CONSTRAINT fk_qualidade_entidade FOREIGN KEY (id_entidade) 
        REFERENCES metadata.meta_entidade(id_entidade)
);

CREATE INDEX idx_meta_qualidade_entidade ON metadata.meta_qualidade(id_entidade);
CREATE INDEX idx_meta_qualidade_atributo ON metadata.meta_qualidade(id_atributo);
CREATE INDEX idx_meta_qualidade_dimensao ON metadata.meta_qualidade(dimensao_qualidade);
CREATE INDEX idx_meta_qualidade_status ON metadata.meta_qualidade(status);

-- =====================================================
-- META_EXECUCAO_QUALIDADE
-- =====================================================
CREATE TABLE metadata.meta_execucao_qualidade (
    id_execucao BIGSERIAL PRIMARY KEY,
    id_regra_qualidade BIGINT NOT NULL,
    data_hora_execucao TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    resultado VARCHAR(20) CHECK (resultado IN ('Sucesso', 'Falha', 'Aviso')),
    total_registros BIGINT,
    registros_validos BIGINT,
    registros_invalidos BIGINT,
    percentual_conformidade DECIMAL(5,2),
    detalhes_falha TEXT,
    acao_tomada VARCHAR(100),
    tempo_execucao_segundos INT,
    usuario_execucao VARCHAR(100),
    
    CONSTRAINT fk_execucao_regra FOREIGN KEY (id_regra_qualidade) 
        REFERENCES metadata.meta_qualidade(id_regra_qualidade)
);

CREATE INDEX idx_exec_qualidade_regra ON metadata.meta_execucao_qualidade(id_regra_qualidade);
CREATE INDEX idx_exec_qualidade_data ON metadata.meta_execucao_qualidade(data_hora_execucao);
CREATE INDEX idx_exec_qualidade_resultado ON metadata.meta_execucao_qualidade(resultado);

-- =====================================================
-- META_PROCESSAMENTO
-- =====================================================
CREATE TABLE metadata.meta_processamento (
    id_processamento BIGSERIAL PRIMARY KEY,
    id_entidade VARCHAR(100) NOT NULL,
    tipo_processamento VARCHAR(50) CHECK (tipo_processamento IN ('Full Load', 'Incremental', 'CDC', 'Merge')),
    camada VARCHAR(20) CHECK (camada IN ('Bronze', 'Silver', 'Gold')),
    data_hora_inicio TIMESTAMP NOT NULL,
    data_hora_fim TIMESTAMP,
    status_processamento VARCHAR(20) CHECK (status_processamento IN ('Sucesso', 'Falha', 'Em Execução', 'Cancelado')),
    registros_lidos BIGINT,
    registros_inseridos BIGINT,
    registros_atualizados BIGINT,
    registros_deletados BIGINT,
    registros_rejeitados BIGINT,
    tamanho_dados_mb DECIMAL(12,2),
    versao_carga INT,
    pipeline_job VARCHAR(200),
    servidor_execucao VARCHAR(100),
    mensagem_erro TEXT,
    log_execucao TEXT,
    
    CONSTRAINT fk_processamento_entidade FOREIGN KEY (id_entidade) 
        REFERENCES metadata.meta_entidade(id_entidade)
);

CREATE INDEX idx_meta_proc_entidade ON metadata.meta_processamento(id_entidade);
CREATE INDEX idx_meta_proc_data ON metadata.meta_processamento(data_hora_inicio);
CREATE INDEX idx_meta_proc_status ON metadata.meta_processamento(status_processamento);
CREATE INDEX idx_meta_proc_pipeline ON metadata.meta_processamento(pipeline_job);

-- =====================================================
-- META_VERSIONAMENTO
-- =====================================================
CREATE TABLE metadata.meta_versionamento (
    id_versao BIGSERIAL PRIMARY KEY,
    id_entidade VARCHAR(100) NOT NULL,
    numero_versao INT NOT NULL,
    tipo_mudanca VARCHAR(50) CHECK (tipo_mudanca IN ('Criação', 'Alteração', 'Exclusão', 'Rename', 'Add Column', 'Drop Column')),
    descricao_mudanca TEXT NOT NULL,
    script_ddl TEXT,
    impacto_estimado TEXT,
    data_aplicacao TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    usuario_responsavel VARCHAR(100),
    aprovador VARCHAR(100),
    ticket_mudanca VARCHAR(50),
    ambiente VARCHAR(20) CHECK (ambiente IN ('Dev', 'Homolog', 'Prod')),
    rollback_disponivel BOOLEAN DEFAULT FALSE,
    script_rollback TEXT,
    
    CONSTRAINT fk_versao_entidade FOREIGN KEY (id_entidade) 
        REFERENCES metadata.meta_entidade(id_entidade)
);

CREATE INDEX idx_meta_versao_entidade ON metadata.meta_versionamento(id_entidade);
CREATE INDEX idx_meta_versao_numero ON metadata.meta_versionamento(numero_versao);
CREATE INDEX idx_meta_versao_ambiente ON metadata.meta_versionamento(ambiente);

-- =====================================================
-- META_CLASSIFICACAO
-- =====================================================
CREATE TABLE metadata.meta_classificacao (
    id_classificacao BIGSERIAL PRIMARY KEY,
    id_entidade VARCHAR(100) NOT NULL,
    id_atributo VARCHAR(100),
    nivel_classificacao VARCHAR(50) CHECK (nivel_classificacao IN ('Público', 'Interno', 'Confidencial', 'PII', 'PII Sensível', 'Técnico')),
    tipo_dado_sensivel VARCHAR(100),
    categoria_lgpd VARCHAR(100),
    finalidade_coleta TEXT,
    base_legal VARCHAR(200),
    consentimento_necessario BOOLEAN DEFAULT FALSE,
    tempo_retencao VARCHAR(100),
    compartilhamento_externo BOOLEAN DEFAULT FALSE,
    destinatarios TEXT,
    medidas_seguranca TEXT,
    mascara_aplicada VARCHAR(100),
    criptografia VARCHAR(50),
    data_classificacao DATE DEFAULT CURRENT_DATE,
    revisor VARCHAR(100),
    proxima_revisao DATE,
    
    CONSTRAINT fk_class_entidade FOREIGN KEY (id_entidade) 
        REFERENCES metadata.meta_entidade(id_entidade)
);

CREATE INDEX idx_meta_class_entidade ON metadata.meta_classificacao(id_entidade);
CREATE INDEX idx_meta_class_nivel ON metadata.meta_classificacao(nivel_classificacao);
CREATE INDEX idx_meta_class_lgpd ON metadata.meta_classificacao(categoria_lgpd);

-- =====================================================
-- Views Úteis
-- =====================================================

-- View: Mapa de Linhagem Completo
CREATE OR REPLACE VIEW metadata.vw_mapa_linhagem AS
SELECT 
    l.id_linhagem,
    eo.nome_entidade AS entidade_origem,
    eo.camada AS camada_origem,
    ao.nome_atributo AS atributo_origem,
    l.tipo_transformacao,
    l.descricao_transformacao,
    ed.nome_entidade AS entidade_destino,
    ed.camada AS camada_destino,
    ad.nome_atributo AS atributo_destino,
    l.pipeline,
    l.status
FROM metadata.meta_linhagem l
INNER JOIN metadata.meta_entidade eo ON l.id_entidade_origem = eo.id_entidade
INNER JOIN metadata.meta_entidade ed ON l.id_entidade_destino = ed.id_entidade
LEFT JOIN metadata.meta_atributo ao ON l.id_atributo_origem = ao.id_atributo
LEFT JOIN metadata.meta_atributo ad ON l.id_atributo_destino = ad.id_atributo;

-- View: Resumo de Qualidade por Entidade
CREATE OR REPLACE VIEW metadata.vw_resumo_qualidade AS
SELECT 
    e.nome_entidade,
    e.camada,
    COUNT(DISTINCT q.id_regra_qualidade) AS total_regras,
    COUNT(DISTINCT CASE WHEN q.status = 'Ativa' THEN q.id_regra_qualidade END) AS regras_ativas,
    AVG(eq.percentual_conformidade) AS conformidade_media,
    MAX(eq.data_hora_execucao) AS ultima_execucao
FROM metadata.meta_entidade e
LEFT JOIN metadata.meta_qualidade q ON e.id_entidade = q.id_entidade
LEFT JOIN metadata.meta_execucao_qualidade eq ON q.id_regra_qualidade = eq.id_regra_qualidade
GROUP BY e.nome_entidade, e.camada;

-- View: Catálogo Completo
CREATE OR REPLACE VIEW metadata.vw_catalogo_completo AS
SELECT 
    e.nome_entidade,
    e.nome_negocio AS nome_negocio_entidade,
    e.dominio,
    e.subdominio,
    e.camada,
    a.nome_atributo,
    a.nome_negocio AS nome_negocio_atributo,
    a.tipo_dado_tecnico,
    a.obrigatorio,
    a.classificacao_dados,
    e.proprietario_dados,
    e.steward_dados,
    e.status
FROM metadata.meta_entidade e
LEFT JOIN metadata.meta_atributo a ON e.id_entidade = a.id_entidade
WHERE e.status = 'Ativo' AND (a.status = 'Ativo' OR a.status IS NULL);

-- =====================================================
-- Comentários
-- =====================================================
COMMENT ON TABLE metadata.meta_entidade IS 'Catálogo de todas as entidades (tabelas/views) do sistema';
COMMENT ON TABLE metadata.meta_atributo IS 'Catálogo de todos os atributos (colunas) das entidades';
COMMENT ON TABLE metadata.meta_linhagem IS 'Rastreabilidade da origem e transformações dos dados (Data Lineage)';
COMMENT ON TABLE metadata.meta_qualidade IS 'Definições de regras de qualidade de dados';
COMMENT ON TABLE metadata.meta_execucao_qualidade IS 'Histórico de execuções das regras de qualidade';
COMMENT ON TABLE metadata.meta_processamento IS 'Histórico de processamentos e cargas de dados';
COMMENT ON TABLE metadata.meta_versionamento IS 'Controle de versões das estruturas de dados';
COMMENT ON TABLE metadata.meta_classificacao IS 'Classificação de dados para segurança e privacidade (LGPD)';
