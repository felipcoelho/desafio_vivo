# 1. Modelo de Dados Integrado
## Case: Qualidade do Sinal e Valor dos Planos

---

## 1.1 Visão Geral

O modelo de dados proposto segue uma **arquitetura em camadas** (Medallion Architecture) com as camadas Bronze, Silver e Gold, permitindo integração eficiente entre fontes internas e externas, com foco em qualidade de sinal de rede e análise de valor dos planos.

---

## 1.2 Arquitetura de Camadas

### **Bronze Layer (Raw Data)**
Dados brutos das fontes originais, sem transformação significativa.

### **Silver Layer (Curated Data)**
Dados limpos, padronizados e enriquecidos.

### **Gold Layer (Business Data)**
Dados agregados e prontos para consumo analítico.

---

## 1.3 Modelo Conceitual

```
┌─────────────────────────────────────────────────────────────────┐
│                        GOLD LAYER                               │
│  ┌──────────────────────────────────────────────────────────┐  │
│  │         FATO_QUALIDADE_SINAL_VALOR_PLANO                 │  │
│  │  - sk_cliente                                            │  │
│  │  - sk_plano                                              │  │
│  │  - sk_localidade                                         │  │
│  │  - sk_tempo                                              │  │
│  │  - qualidade_media_sinal                                 │  │
│  │  - valor_plano                                           │  │
│  │  - receita_gerada                                        │  │
│  │  - qtd_reclamacoes                                       │  │
│  │  - satisfacao_cliente                                    │  │
│  │  - churn_risk_score                                      │  │
│  └──────────────────────────────────────────────────────────┘  │
│         │              │              │              │          │
│         │              │              │              │          │
│    ┌────┴───┐    ┌────┴────┐    ┌────┴────┐   ┌────┴────┐    │
│    │DIM_    │    │DIM_     │    │DIM_     │   │DIM_     │    │
│    │CLIENTE │    │PLANO    │    │LOCALID. │   │TEMPO    │    │
│    └────────┘    └─────────┘    └─────────┘   └─────────┘    │
└─────────────────────────────────────────────────────────────────┘

┌─────────────────────────────────────────────────────────────────┐
│                       SILVER LAYER                              │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐         │
│  │   CLIENTES   │  │   EVENTOS    │  │  CONTRATOS   │         │
│  │   UNIFICADO  │  │   REDE       │  │  FINANCEIROS │         │
│  └──────────────┘  └──────────────┘  └──────────────┘         │
└─────────────────────────────────────────────────────────────────┘

┌─────────────────────────────────────────────────────────────────┐
│                       BRONZE LAYER                              │
│  ┌──────────┐  ┌──────────┐  ┌──────────┐  ┌──────────┐       │
│  │ Sistema  │  │ Cadastro │  │ Tráfego  │  │   Base   │       │
│  │Financeiro│  │ Clientes │  │  Rede    │  │  Única   │       │
│  └──────────┘  └──────────┘  └──────────┘  └──────────┘       │
└─────────────────────────────────────────────────────────────────┘
```

---

## 1.4 Modelo Lógico Detalhado

### **CAMADA GOLD - Modelo Dimensional**

#### **FATO_QUALIDADE_SINAL_VALOR_PLANO**
Tabela de fatos principal com métricas de qualidade e valor.

| Atributo | Tipo | Descrição |
|----------|------|-----------|
| `sk_fato` | BIGINT | Surrogate key da fato (PK) |
| `sk_cliente` | BIGINT | FK para DIM_CLIENTE |
| `sk_plano` | BIGINT | FK para DIM_PLANO |
| `sk_localidade` | BIGINT | FK para DIM_LOCALIDADE |
| `sk_tempo` | INT | FK para DIM_TEMPO |
| `id_evento_negocio` | VARCHAR(50) | ID natural do evento |
| `qualidade_media_sinal_dbm` | DECIMAL(5,2) | Qualidade média do sinal em dBm |
| `percentual_cobertura_4g` | DECIMAL(5,2) | % de tempo com cobertura 4G |
| `percentual_cobertura_5g` | DECIMAL(5,2) | % de tempo com cobertura 5G |
| `latencia_media_ms` | DECIMAL(8,2) | Latência média em ms |
| `velocidade_download_mbps` | DECIMAL(10,2) | Velocidade média de download |
| `velocidade_upload_mbps` | DECIMAL(10,2) | Velocidade média de upload |
| `qtd_chamadas_queda` | INT | Quantidade de chamadas com queda |
| `qtd_total_chamadas` | INT | Total de chamadas realizadas |
| `taxa_sucesso_chamadas` | DECIMAL(5,2) | Taxa de sucesso das chamadas (%) |
| `valor_plano_contratado` | DECIMAL(10,2) | Valor do plano contratado |
| `valor_franquia_dados_gb` | DECIMAL(8,2) | Franquia de dados em GB |
| `consumo_dados_gb` | DECIMAL(10,2) | Consumo real de dados |
| `percentual_uso_franquia` | DECIMAL(5,2) | % de uso da franquia |
| `receita_gerada` | DECIMAL(10,2) | Receita total gerada |
| `qtd_reclamacoes` | INT | Quantidade de reclamações |
| `satisfacao_cliente_nps` | INT | NPS do cliente (-100 a 100) |
| `churn_risk_score` | DECIMAL(5,2) | Score de risco de churn (0-100) |
| `data_inicio_periodo` | DATE | Data início do período de medição |
| `data_fim_periodo` | DATE | Data fim do período de medição |
| `data_carga` | TIMESTAMP | Data/hora da carga dos dados |
| `versao_carga` | INT | Versão da carga |

**Índices:**
- PK: `sk_fato`
- FK: `sk_cliente`, `sk_plano`, `sk_localidade`, `sk_tempo`
- Índice composto: `(sk_cliente, sk_tempo, sk_plano)`

---

#### **DIM_CLIENTE**
Dimensão de clientes com SCD Tipo 2 (histórico).

| Atributo | Tipo | Descrição |
|----------|------|-----------|
| `sk_cliente` | BIGINT | Surrogate key (PK) |
| `id_cliente_natural` | VARCHAR(50) | ID natural do cliente |
| `cpf_cnpj` | VARCHAR(14) | CPF/CNPJ (mascarado) |
| `nome_cliente` | VARCHAR(200) | Nome do cliente |
| `tipo_pessoa` | VARCHAR(2) | PF ou PJ |
| `data_nascimento` | DATE | Data de nascimento |
| `genero` | VARCHAR(1) | M/F/O |
| `email` | VARCHAR(255) | E-mail do cliente |
| `telefone_contato` | VARCHAR(20) | Telefone de contato |
| `segmento_cliente` | VARCHAR(50) | Segmento (Premium, Regular, Basic) |
| `classificacao_credito` | VARCHAR(20) | Classificação de crédito |
| `score_credito` | INT | Score de crédito (0-1000) |
| `data_inicio_relacionamento` | DATE | Data do primeiro contrato |
| `status_cliente` | VARCHAR(20) | Ativo, Inativo, Suspenso |
| `flag_vip` | BOOLEAN | Indicador de cliente VIP |
| `tempo_relacionamento_meses` | INT | Tempo de relacionamento |
| `data_inicio_vigencia` | DATE | Início vigência do registro (SCD2) |
| `data_fim_vigencia` | DATE | Fim vigência do registro (SCD2) |
| `flag_registro_atual` | BOOLEAN | Registro atual (SCD2) |
| `data_carga` | TIMESTAMP | Data/hora da carga |

**Índices:**
- PK: `sk_cliente`
- UK: `id_cliente_natural`, `data_inicio_vigencia`
- Índice: `flag_registro_atual`, `status_cliente`

---

#### **DIM_PLANO**
Dimensão de planos comerciais.

| Atributo | Tipo | Descrição |
|----------|------|-----------|
| `sk_plano` | BIGINT | Surrogate key (PK) |
| `id_plano_natural` | VARCHAR(50) | ID natural do plano |
| `nome_plano` | VARCHAR(200) | Nome comercial do plano |
| `tipo_plano` | VARCHAR(50) | Pós-pago, Pré-pago, Controle |
| `categoria_plano` | VARCHAR(50) | Individual, Família, Empresarial |
| `tecnologia_principal` | VARCHAR(10) | 3G, 4G, 5G |
| `franquia_dados_gb` | DECIMAL(8,2) | Franquia de dados em GB |
| `franquia_voz_minutos` | INT | Franquia de voz em minutos |
| `franquia_sms` | INT | Franquia de SMS |
| `valor_plano` | DECIMAL(10,2) | Valor mensal do plano |
| `flag_dados_ilimitados` | BOOLEAN | Indica dados ilimitados |
| `flag_voz_ilimitada` | BOOLEAN | Indica voz ilimitada |
| `flag_roaming_internacional` | BOOLEAN | Inclui roaming internacional |
| `beneficios_adicionais` | TEXT | Lista de benefícios adicionais |
| `data_lancamento` | DATE | Data de lançamento do plano |
| `data_descontinuacao` | DATE | Data de descontinuação |
| `status_plano` | VARCHAR(20) | Ativo, Descontinuado |
| `data_inicio_vigencia` | DATE | Início vigência (SCD2) |
| `data_fim_vigencia` | DATE | Fim vigência (SCD2) |
| `flag_registro_atual` | BOOLEAN | Registro atual (SCD2) |
| `data_carga` | TIMESTAMP | Data/hora da carga |

---

#### **DIM_LOCALIDADE**
Dimensão geográfica com hierarquia.

| Atributo | Tipo | Descrição |
|----------|------|-----------|
| `sk_localidade` | BIGINT | Surrogate key (PK) |
| `id_celula` | VARCHAR(50) | ID da célula de rede |
| `nome_celula` | VARCHAR(100) | Nome da célula |
| `tecnologia_celula` | VARCHAR(10) | 3G, 4G, 5G |
| `latitude` | DECIMAL(10,8) | Latitude da célula |
| `longitude` | DECIMAL(11,8) | Longitude da célula |
| `cep` | VARCHAR(8) | CEP da localidade |
| `logradouro` | VARCHAR(255) | Logradouro |
| `bairro` | VARCHAR(100) | Bairro |
| `cidade` | VARCHAR(100) | Cidade |
| `uf` | VARCHAR(2) | Unidade Federativa |
| `regiao` | VARCHAR(20) | Norte, Sul, Leste, Oeste, Centro |
| `ddd` | VARCHAR(2) | Código DDD |
| `tipo_localidade` | VARCHAR(50) | Urbana, Rural, Industrial |
| `densidade_populacional` | VARCHAR(20) | Alta, Média, Baixa |
| `status_celula` | VARCHAR(20) | Ativa, Manutenção, Inativa |
| `capacidade_celula` | INT | Capacidade em usuários simultâneos |
| `data_ativacao` | DATE | Data de ativação da célula |
| `data_carga` | TIMESTAMP | Data/hora da carga |

---

#### **DIM_TEMPO**
Dimensão temporal padrão.

| Atributo | Tipo | Descrição |
|----------|------|-----------|
| `sk_tempo` | INT | Surrogate key (PK) - formato YYYYMMDD |
| `data_completa` | DATE | Data completa |
| `ano` | INT | Ano |
| `semestre` | INT | Semestre (1 ou 2) |
| `trimestre` | INT | Trimestre (1-4) |
| `mes` | INT | Mês (1-12) |
| `nome_mes` | VARCHAR(20) | Nome do mês |
| `dia` | INT | Dia do mês (1-31) |
| `dia_semana` | INT | Dia da semana (1-7) |
| `nome_dia_semana` | VARCHAR(20) | Nome do dia da semana |
| `semana_ano` | INT | Semana do ano (1-53) |
| `flag_feriado` | BOOLEAN | Indica se é feriado |
| `nome_feriado` | VARCHAR(100) | Nome do feriado |
| `flag_fim_semana` | BOOLEAN | Indica fim de semana |
| `flag_dia_util` | BOOLEAN | Indica dia útil |
| `data_carga` | TIMESTAMP | Data/hora da carga |

---

### **CAMADA SILVER - Dados Curados**

#### **SLV_CLIENTE_UNIFICADO**
Visão unificada do cliente a partir das fontes.

| Atributo | Tipo | Descrição |
|----------|------|-----------|
| `id_cliente` | VARCHAR(50) | ID único do cliente (PK) |
| `cpf_cnpj` | VARCHAR(14) | CPF/CNPJ |
| `nome_completo` | VARCHAR(200) | Nome completo |
| `tipo_pessoa` | VARCHAR(2) | PF/PJ |
| `data_nascimento` | DATE | Data de nascimento |
| `genero` | VARCHAR(1) | Gênero |
| `email_principal` | VARCHAR(255) | E-mail principal |
| `telefone_principal` | VARCHAR(20) | Telefone principal |
| `cep` | VARCHAR(8) | CEP residencial |
| `endereco_completo` | TEXT | Endereço completo |
| `cidade` | VARCHAR(100) | Cidade |
| `uf` | VARCHAR(2) | UF |
| `segmento` | VARCHAR(50) | Segmento de cliente |
| `score_credito` | INT | Score de crédito |
| `classificacao_credito` | VARCHAR(20) | Classificação |
| `data_cadastro` | DATE | Data do cadastro |
| `status` | VARCHAR(20) | Status do cliente |
| `origem_dados` | VARCHAR(100) | Sistema origem |
| `data_ultima_atualizacao` | TIMESTAMP | Última atualização |
| `data_carga` | TIMESTAMP | Data da carga |
| `hash_registro` | VARCHAR(64) | Hash MD5 para controle |

---

#### **SLV_EVENTO_REDE**
Eventos de rede processados e enriquecidos.

| Atributo | Tipo | Descrição |
|----------|------|-----------|
| `id_evento` | VARCHAR(50) | ID único do evento (PK) |
| `id_cliente` | VARCHAR(50) | ID do cliente (FK) |
| `id_linha` | VARCHAR(20) | Número da linha |
| `id_celula` | VARCHAR(50) | ID da célula |
| `timestamp_evento` | TIMESTAMP | Data/hora do evento |
| `tipo_evento` | VARCHAR(50) | Tipo do evento |
| `tecnologia` | VARCHAR(10) | 3G/4G/5G |
| `intensidade_sinal_dbm` | DECIMAL(5,2) | Intensidade do sinal |
| `qualidade_sinal` | VARCHAR(20) | Excelente/Bom/Regular/Ruim |
| `latencia_ms` | DECIMAL(8,2) | Latência em ms |
| `velocidade_download_mbps` | DECIMAL(10,2) | Velocidade download |
| `velocidade_upload_mbps` | DECIMAL(10,2) | Velocidade upload |
| `tipo_conexao` | VARCHAR(20) | Voz, Dados, SMS |
| `duracao_segundos` | INT | Duração da conexão |
| `volume_dados_mb` | DECIMAL(10,2) | Volume de dados |
| `status_chamada` | VARCHAR(20) | Sucesso, Queda, Falha |
| `motivo_falha` | VARCHAR(100) | Motivo da falha |
| `latitude` | DECIMAL(10,8) | Latitude do evento |
| `longitude` | DECIMAL(11,8) | Longitude do evento |
| `data_particao` | DATE | Data de partição |
| `data_carga` | TIMESTAMP | Data da carga |

---

#### **SLV_CONTRATO_FINANCEIRO**
Contratos e informações financeiras.

| Atributo | Tipo | Descrição |
|----------|------|-----------|
| `id_contrato` | VARCHAR(50) | ID do contrato (PK) |
| `id_cliente` | VARCHAR(50) | ID do cliente (FK) |
| `id_linha` | VARCHAR(20) | Número da linha |
| `id_plano` | VARCHAR(50) | ID do plano |
| `data_ativacao` | DATE | Data de ativação |
| `data_cancelamento` | DATE | Data de cancelamento |
| `status_contrato` | VARCHAR(20) | Ativo, Cancelado, Suspenso |
| `valor_plano` | DECIMAL(10,2) | Valor do plano |
| `valor_franquia_dados` | DECIMAL(8,2) | Franquia em GB |
| `dia_vencimento` | INT | Dia do vencimento |
| `forma_pagamento` | VARCHAR(50) | Forma de pagamento |
| `valor_fatura_atual` | DECIMAL(10,2) | Valor da fatura atual |
| `valor_fatura_anterior` | DECIMAL(10,2) | Valor da fatura anterior |
| `status_pagamento` | VARCHAR(20) | Pago, Pendente, Atrasado |
| `dias_atraso` | INT | Dias de atraso |
| `qtd_faturas_atrasadas` | INT | Quantidade de faturas em atraso |
| `valor_total_devido` | DECIMAL(10,2) | Total em débito |
| `data_ultima_fatura` | DATE | Data da última fatura |
| `data_carga` | TIMESTAMP | Data da carga |

---

### **CAMADA BRONZE - Dados Brutos**

#### **BRZ_SISTEMA_FINANCEIRO**
Espelho das tabelas do sistema financeiro.

```sql
-- Estrutura varia conforme sistema origem
-- Preserva estrutura original
-- Particionado por data de carga
```

#### **BRZ_CADASTRO_CLIENTES**
Espelho do cadastro de clientes.

#### **BRZ_TRAFEGO_REDE**
Dados brutos de tráfego de rede.

#### **BRZ_BASE_UNICA**
Espelho da base única de clientes.

---

## 1.5 Relacionamentos e Cardinalidade

```
DIM_CLIENTE (1) ────── (N) FATO_QUALIDADE_SINAL_VALOR_PLANO
DIM_PLANO (1) ──────── (N) FATO_QUALIDADE_SINAL_VALOR_PLANO
DIM_LOCALIDADE (1) ─── (N) FATO_QUALIDADE_SINAL_VALOR_PLANO
DIM_TEMPO (1) ──────── (N) FATO_QUALIDADE_SINAL_VALOR_PLANO

SLV_CLIENTE_UNIFICADO (1) ── (N) SLV_EVENTO_REDE
SLV_CLIENTE_UNIFICADO (1) ── (N) SLV_CONTRATO_FINANCEIRO
```

---

## 1.6 Estratégia de Particionamento

### **Gold Layer**
- **FATO_QUALIDADE_SINAL_VALOR_PLANO**: Particionada por `data_inicio_periodo` (mensal)

### **Silver Layer**
- **SLV_EVENTO_REDE**: Particionada por `data_particao` (diária)
- **SLV_CONTRATO_FINANCEIRO**: Particionada por `data_ativacao` (mensal)

### **Bronze Layer**
- Todas as tabelas: Particionadas por `data_carga` (diária)

---

## 1.7 Fluxo de Integração de Dados

```
┌───────────────┐
│ Fontes Origem │
└───────┬───────┘
        │ Extração (CDC/Batch)
        ▼
┌───────────────┐
│ BRONZE LAYER  │ ← Dados Brutos (Imutáveis)
└───────┬───────┘
        │ Limpeza + Padronização
        ▼
┌───────────────┐
│ SILVER LAYER  │ ← Dados Curados
└───────┬───────┘
        │ Agregação + Modelagem Dimensional
        ▼
┌───────────────┐
│  GOLD LAYER   │ ← Dados Analíticos
└───────────────┘
```

---

## 1.8 Considerações Técnicas

### **Performance**
- Índices otimizados para consultas analíticas
- Particionamento para melhor performance de queries
- Estratégia de compressão de dados históricos

### **Escalabilidade**
- Arquitetura suporta crescimento de volume
- Separação de dados hot/warm/cold
- Possibilidade de distribuição horizontal

### **Governança**
- Rastreabilidade completa via metadados
- Versionamento de cargas
- Auditoria de alterações (SCD Tipo 2)

---

## 1.9 Tecnologias Recomendadas

- **Bronze/Silver/Gold**: Azure Data Lake Storage ou AWS S3
- **Processamento**: Azure Databricks ou AWS Glue
- **Orquestração**: Azure Data Factory ou Apache Airflow
- **Catálogo**: Azure Purview ou AWS Glue Catalog
- **Consumo**: Azure Synapse Analytics ou Snowflake

---

**Próximo**: [2. Catálogo de Dados e Glossário](../02_catalogo_glossario/)
