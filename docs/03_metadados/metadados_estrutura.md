# 3. Metadados Técnicos e de Negócio
## Case: Qualidade do Sinal e Valor dos Planos

---

## 3.1 Visão Geral

A estrutura de metadados proposta permite **rastreabilidade completa**, **classificação adequada** e **versionamento** dos dados ao longo de seu ciclo de vida. Os metadados são organizados em três camadas principais:

1. **Metadados Técnicos**: Informações sobre estrutura física e técnica dos dados
2. **Metadados de Negócio**: Informações sobre significado, contexto e regras de negócio
3. **Metadados Operacionais**: Informações sobre processamento, linhagem e qualidade

---

## 3.2 Modelo de Metadados

### **Arquitetura de Metadados**

```
┌─────────────────────────────────────────────────────────┐
│              CATÁLOGO DE METADADOS                      │
├─────────────────────────────────────────────────────────┤
│                                                         │
│  ┌─────────────────┐  ┌──────────────────┐            │
│  │   METADADOS     │  │    METADADOS     │            │
│  │   TÉCNICOS      │  │   DE NEGÓCIO     │            │
│  │                 │  │                  │            │
│  │ • Estrutura     │  │ • Proprietário   │            │
│  │ • Tipo de Dado  │  │ • Definição      │            │
│  │ • Localização   │  │ • Regras         │            │
│  │ • Formato       │  │ • Glossário      │            │
│  └─────────────────┘  └──────────────────┘            │
│                                                         │
│  ┌──────────────────────────────────────┐             │
│  │      METADADOS OPERACIONAIS          │             │
│  │                                      │             │
│  │ • Linhagem (Lineage)                │             │
│  │ • Qualidade                          │             │
│  │ • Processamento                      │             │
│  │ • Auditoria                          │             │
│  └──────────────────────────────────────┘             │
│                                                         │
└─────────────────────────────────────────────────────────┘
```

---

## 3.3 Estrutura de Tabelas de Metadados

### **META_ENTIDADE**
Catálogo de todas as entidades (tabelas) do sistema.

| Atributo | Tipo | Descrição |
|----------|------|-----------|
| `id_entidade` | VARCHAR(100) | Identificador único da entidade (PK) |
| `nome_entidade` | VARCHAR(100) | Nome técnico da entidade |
| `nome_negocio` | VARCHAR(200) | Nome de negócio da entidade |
| `descricao` | TEXT | Descrição detalhada da entidade |
| `dominio` | VARCHAR(100) | Domínio de dados ao qual pertence |
| `subdominio` | VARCHAR(100) | Subdomínio de dados |
| `camada` | VARCHAR(20) | Bronze, Silver ou Gold |
| `schema_database` | VARCHAR(100) | Schema/Database onde está localizada |
| `tipo_entidade` | VARCHAR(50) | Tabela, View, Materializada |
| `proprietario_dados` | VARCHAR(200) | Proprietário do domínio de dados |
| `steward_dados` | VARCHAR(200) | Steward responsável pela entidade |
| `classificacao_dados` | VARCHAR(50) | Público, Confidencial, PII, etc |
| `frequencia_atualizacao` | VARCHAR(50) | Tempo real, Diário, Mensal, etc |
| `periodo_retencao` | VARCHAR(100) | Política de retenção |
| `fonte_origem` | VARCHAR(200) | Sistema ou fonte de origem |
| `data_criacao` | DATE | Data de criação da entidade |
| `data_ultima_alteracao` | DATE | Data da última alteração estrutural |
| `versao_atual` | INT | Versão atual da estrutura |
| `status` | VARCHAR(20) | Ativo, Deprecated, Descontinuado |
| `tags` | TEXT | Tags para busca e categorização |
| `documentacao_url` | VARCHAR(500) | Link para documentação adicional |

---

### **META_ATRIBUTO**
Catálogo de todos os atributos (colunas) das entidades.

| Atributo | Tipo | Descrição |
|----------|------|-----------|
| `id_atributo` | VARCHAR(100) | Identificador único do atributo (PK) |
| `id_entidade` | VARCHAR(100) | Entidade à qual pertence (FK) |
| `nome_atributo` | VARCHAR(100) | Nome técnico do atributo |
| `nome_negocio` | VARCHAR(200) | Nome de negócio do atributo |
| `descricao` | TEXT | Descrição detalhada do atributo |
| `tipo_dado_tecnico` | VARCHAR(50) | VARCHAR, INT, DECIMAL, DATE, etc |
| `tamanho` | VARCHAR(20) | Tamanho ou precisão do campo |
| `tipo_dado_negocio` | VARCHAR(50) | Identificador, Métrica, Dimensão, etc |
| `obrigatorio` | BOOLEAN | Campo obrigatório (NOT NULL) |
| `chave_primaria` | BOOLEAN | Faz parte da chave primária |
| `chave_estrangeira` | BOOLEAN | É chave estrangeira |
| `entidade_referenciada` | VARCHAR(100) | Entidade referenciada (se FK) |
| `classificacao_dados` | VARCHAR(50) | Público, Confidencial, PII, etc |
| `formato_padrao` | VARCHAR(100) | Formato esperado (ex: YYYY-MM-DD) |
| `dominio_valores` | TEXT | Valores válidos ou intervalo |
| `valor_padrao` | VARCHAR(100) | Valor padrão |
| `mascara_exibicao` | VARCHAR(100) | Máscara de exibição |
| `regras_validacao` | TEXT | Regras de validação aplicáveis |
| `origem_dado` | VARCHAR(200) | Origem do dado |
| `transformacoes` | TEXT | Transformações aplicadas |
| `versao_inicio` | INT | Versão em que foi criado |
| `versao_fim` | INT | Versão em que foi descontinuado |
| `status` | VARCHAR(20) | Ativo, Deprecated, Descontinuado |
| `tags` | TEXT | Tags para busca |

---

### **META_LINHAGEM**
Rastreabilidade da origem e transformações dos dados (Data Lineage).

| Atributo | Tipo | Descrição |
|----------|------|-----------|
| `id_linhagem` | BIGINT | Identificador único (PK) |
| `id_entidade_origem` | VARCHAR(100) | Entidade de origem |
| `id_atributo_origem` | VARCHAR(100) | Atributo de origem |
| `id_entidade_destino` | VARCHAR(100) | Entidade de destino |
| `id_atributo_destino` | VARCHAR(100) | Atributo de destino |
| `tipo_transformacao` | VARCHAR(50) | Cópia, Agregação, Cálculo, Lookup, etc |
| `descricao_transformacao` | TEXT | Descrição da transformação |
| `regra_negocio` | TEXT | Regra de negócio aplicada |
| `formula_calculo` | TEXT | Fórmula ou expressão SQL |
| `pipeline` | VARCHAR(200) | Pipeline ou job que realiza a transformação |
| `ferramenta` | VARCHAR(100) | Ferramenta utilizada (Databricks, Airflow, etc) |
| `frequencia_execucao` | VARCHAR(50) | Frequência de execução |
| `ordem_execucao` | INT | Ordem no fluxo de transformação |
| `dependencias` | TEXT | Dependências de outras transformações |
| `data_criacao` | DATE | Data de criação da linhagem |
| `data_ultima_execucao` | TIMESTAMP | Última execução |
| `versao` | INT | Versão da transformação |
| `status` | VARCHAR(20) | Ativo, Inativo |

---

### **META_QUALIDADE**
Definições e métricas de qualidade de dados.

| Atributo | Tipo | Descrição |
|----------|------|-----------|
| `id_regra_qualidade` | BIGINT | Identificador único (PK) |
| `id_entidade` | VARCHAR(100) | Entidade monitorada |
| `id_atributo` | VARCHAR(100) | Atributo monitorado (opcional) |
| `nome_regra` | VARCHAR(200) | Nome da regra de qualidade |
| `descricao_regra` | TEXT | Descrição da regra |
| `dimensao_qualidade` | VARCHAR(50) | Completude, Acurácia, Consistência, etc |
| `tipo_validacao` | VARCHAR(50) | Not Null, Range, Format, Referencial, etc |
| `expressao_validacao` | TEXT | Expressão SQL ou lógica de validação |
| `valor_esperado` | VARCHAR(100) | Valor ou condição esperada |
| `nivel_critico` | VARCHAR(20) | Crítico, Alto, Médio, Baixo |
| `acao_falha` | VARCHAR(50) | Rejeitar, Alertar, Quarentena |
| `proprietario_regra` | VARCHAR(200) | Responsável pela regra |
| `frequencia_execucao` | VARCHAR(50) | Frequência de validação |
| `data_criacao` | DATE | Data de criação da regra |
| `data_ativacao` | DATE | Data de ativação |
| `data_desativacao` | DATE | Data de desativação |
| `versao` | INT | Versão da regra |
| `status` | VARCHAR(20) | Ativa, Inativa, Em Teste |

---

### **META_EXECUCAO_QUALIDADE**
Histórico de execuções das regras de qualidade.

| Atributo | Tipo | Descrição |
|----------|------|-----------|
| `id_execucao` | BIGINT | Identificador único (PK) |
| `id_regra_qualidade` | BIGINT | Regra executada (FK) |
| `data_hora_execucao` | TIMESTAMP | Data/hora da execução |
| `resultado` | VARCHAR(20) | Sucesso, Falha, Aviso |
| `total_registros` | BIGINT | Total de registros verificados |
| `registros_validos` | BIGINT | Registros que passaram na validação |
| `registros_invalidos` | BIGINT | Registros que falharam |
| `percentual_conformidade` | DECIMAL(5,2) | % de conformidade |
| `detalhes_falha` | TEXT | Detalhes dos registros com falha |
| `acao_tomada` | VARCHAR(100) | Ação executada |
| `tempo_execucao_segundos` | INT | Tempo de execução |
| `usuario_execucao` | VARCHAR(100) | Usuário ou sistema que executou |

---

### **META_PROCESSAMENTO**
Metadados de processamento e carga de dados.

| Atributo | Tipo | Descrição |
|----------|------|-----------|
| `id_processamento` | BIGINT | Identificador único (PK) |
| `id_entidade` | VARCHAR(100) | Entidade processada |
| `tipo_processamento` | VARCHAR(50) | Full Load, Incremental, CDC |
| `camada` | VARCHAR(20) | Bronze, Silver, Gold |
| `data_hora_inicio` | TIMESTAMP | Início do processamento |
| `data_hora_fim` | TIMESTAMP | Fim do processamento |
| `status_processamento` | VARCHAR(20) | Sucesso, Falha, Em Execução |
| `registros_lidos` | BIGINT | Registros lidos da origem |
| `registros_inseridos` | BIGINT | Registros inseridos |
| `registros_atualizados` | BIGINT | Registros atualizados |
| `registros_deletados` | BIGINT | Registros deletados |
| `registros_rejeitados` | BIGINT | Registros rejeitados |
| `tamanho_dados_mb` | DECIMAL(12,2) | Tamanho dos dados processados |
| `versao_carga` | INT | Versão da carga |
| `pipeline_job` | VARCHAR(200) | Nome do pipeline ou job |
| `servidor_execucao` | VARCHAR(100) | Servidor que executou |
| `mensagem_erro` | TEXT | Mensagem de erro (se houver) |
| `log_execucao` | TEXT | Log detalhado da execução |

---

### **META_VERSIONAMENTO**
Controle de versões das estruturas de dados.

| Atributo | Tipo | Descrição |
|----------|------|-----------|
| `id_versao` | BIGINT | Identificador único (PK) |
| `id_entidade` | VARCHAR(100) | Entidade versionada |
| `numero_versao` | INT | Número da versão |
| `tipo_mudanca` | VARCHAR(50) | Criação, Alteração, Exclusão |
| `descricao_mudanca` | TEXT | Descrição das mudanças |
| `script_ddl` | TEXT | Script DDL aplicado |
| `impacto_estimado` | TEXT | Impacto estimado da mudança |
| `data_aplicacao` | TIMESTAMP | Data/hora da aplicação |
| `usuario_responsavel` | VARCHAR(100) | Usuário que aplicou a mudança |
| `aprovador` | VARCHAR(100) | Aprovador da mudança |
| `ticket_mudanca` | VARCHAR(50) | Número do ticket/chamado |
| `ambiente` | VARCHAR(20) | Dev, Homolog, Prod |
| `rollback_disponivel` | BOOLEAN | Possui script de rollback |
| `script_rollback` | TEXT | Script para reverter a mudança |

---

### **META_CLASSIFICACAO**
Classificação de dados para segurança e privacidade.

| Atributo | Tipo | Descrição |
|----------|------|-----------|
| `id_classificacao` | BIGINT | Identificador único (PK) |
| `id_entidade` | VARCHAR(100) | Entidade classificada |
| `id_atributo` | VARCHAR(100) | Atributo classificado (opcional) |
| `nivel_classificacao` | VARCHAR(50) | Público, Interno, Confidencial, PII, etc |
| `tipo_dado_sensivel` | VARCHAR(100) | CPF, E-mail, Score Crédito, etc |
| `categoria_lgpd` | VARCHAR(100) | Categoria LGPD aplicável |
| `finalidade_coleta` | TEXT | Finalidade da coleta do dado |
| `base_legal` | VARCHAR(200) | Base legal (LGPD) |
| `consentimento_necessario` | BOOLEAN | Requer consentimento do titular |
| `tempo_retencao` | VARCHAR(100) | Tempo de retenção |
| `compartilhamento_externo` | BOOLEAN | Pode ser compartilhado externamente |
| `destinatarios` | TEXT | Destinatários do compartilhamento |
| `medidas_seguranca` | TEXT | Medidas de segurança aplicadas |
| `mascara_aplicada` | VARCHAR(100) | Tipo de mascaramento |
| `criptografia` | VARCHAR(50) | Tipo de criptografia |
| `data_classificacao` | DATE | Data da classificação |
| `revisor` | VARCHAR(100) | Responsável pela revisão |
| `proxima_revisao` | DATE | Data da próxima revisão |

---

## 3.4 Exemplo de Mapeamento de Metadados

### **Exemplo: Atributo `cpf_cnpj` da Entidade `SLV_CLIENTE_UNIFICADO`**

#### **Metadados Técnicos**
```yaml
id_atributo: "slv_cliente_unificado.cpf_cnpj"
nome_atributo: "cpf_cnpj"
tipo_dado_tecnico: "VARCHAR(14)"
obrigatorio: true
chave_primaria: false
formato_padrao: "Somente números, 11 dígitos (PF) ou 14 dígitos (PJ)"
```

#### **Metadados de Negócio**
```yaml
nome_negocio: "CPF/CNPJ"
descricao: "Documento de identificação fiscal do cliente (CPF para PF, CNPJ para PJ)"
dominio: "Cliente"
subdominio: "Cadastro"
proprietario_dados: "Diretoria de Cliente"
steward_dados: "Gerente de Cadastro de Clientes"
```

#### **Metadados de Classificação**
```yaml
nivel_classificacao: "PII Sensível"
tipo_dado_sensivel: "Documento de Identificação"
categoria_lgpd: "Dado Pessoal Sensível"
finalidade_coleta: "Identificação e validação de identidade do cliente"
base_legal: "Execução de contrato"
consentimento_necessario: false
tempo_retencao: "5 anos após término do relacionamento"
medidas_seguranca: "Criptografia AES-256, Mascaramento em ambientes não produtivos"
```

#### **Metadados de Linhagem**
```yaml
origem:
  - entidade: "BRZ_BASE_UNICA.CLIENTE"
    atributo: "CPF_CNPJ"
    transformacao: "Limpeza (remoção de caracteres especiais)"
  - entidade: "BRZ_CADASTRO_CLIENTES.CADASTRO"
    atributo: "DOCUMENTO"
    transformacao: "Padronização de formato"

destino:
  - entidade: "GOLD.DIM_CLIENTE"
    atributo: "cpf_cnpj"
    transformacao: "Mascaramento parcial (primeiros 3 e últimos 2 dígitos)"
```

#### **Metadados de Qualidade**
```yaml
regras_qualidade:
  - nome: "CPF_VALIDO"
    tipo: "Format Validation"
    expressao: "VALIDAR_CPF(cpf_cnpj) = TRUE"
    nivel_critico: "Crítico"
    acao_falha: "Rejeitar"
    
  - nome: "CNPJ_VALIDO"
    tipo: "Format Validation"
    expressao: "VALIDAR_CNPJ(cpf_cnpj) = TRUE"
    nivel_critico: "Crítico"
    acao_falha: "Rejeitar"
    
  - nome: "COMPLETUDE_CPF_CNPJ"
    tipo: "Completeness"
    expressao: "cpf_cnpj IS NOT NULL"
    nivel_critico: "Crítico"
    acao_falha: "Rejeitar"
```

---

## 3.5 Fluxo de Rastreabilidade (Data Lineage)

### **Exemplo: Métrica `qualidade_media_sinal_dbm` na Fato**

```
┌──────────────────────────────────────────────────────────────────┐
│                      CAMADA BRONZE                               │
│  BRZ_TRAFEGO_REDE.EVENTO                                         │
│    └─ signal_strength (RAW)                                      │
└──────────────────┬───────────────────────────────────────────────┘
                   │
                   │ Transformação 1: Limpeza
                   │ - Remove valores nulos
                   │ - Filtra valores fora do range (-120 a -50 dBm)
                   ▼
┌──────────────────────────────────────────────────────────────────┐
│                      CAMADA SILVER                               │
│  SLV_EVENTO_REDE.EVENTO                                          │
│    └─ intensidade_sinal_dbm (LIMPO)                              │
└──────────────────┬───────────────────────────────────────────────┘
                   │
                   │ Transformação 2: Agregação
                   │ - Agrupa por cliente, plano, localidade, período
                   │ - Calcula média ponderada por duração
                   │ - Formula: AVG(intensidade_sinal_dbm)
                   ▼
┌──────────────────────────────────────────────────────────────────┐
│                       CAMADA GOLD                                │
│  FATO_QUALIDADE_SINAL_VALOR_PLANO                                │
│    └─ qualidade_media_sinal_dbm (AGREGADO)                       │
└──────────────────────────────────────────────────────────────────┘
```

---

## 3.6 Implementação - Scripts de Criação

### **Script SQL: Tabelas de Metadados**

Ver arquivo: `sql/ddl/03_metadados.sql`

---

## 3.7 Integração com Ferramentas de Catálogo

### **Ferramentas Recomendadas**

#### **Azure Purview**
- Descoberta automatizada de dados
- Linhagem visual de dados
- Glossário de negócio integrado
- Classificação automática de dados sensíveis

#### **AWS Glue Data Catalog**
- Catálogo centralizado de metadados
- Integração com serviços AWS
- Crawlers automáticos

#### **Apache Atlas**
- Open source
- Linhagem de dados end-to-end
- APIs para integração customizada

#### **Collibra**
- Plataforma enterprise de governança
- Workflows de aprovação
- Gestão de políticas de dados

---

## 3.8 Processos de Governança

### **Ciclo de Vida dos Metadados**

```
┌─────────────┐
│   Criação   │ ← Novo dado ou estrutura criada
└──────┬──────┘
       │
       ▼
┌─────────────┐
│ Catalogação │ ← Registro no catálogo de metadados
└──────┬──────┘
       │
       ▼
┌─────────────┐
│Classificação│ ← Atribuição de nível de segurança
└──────┬──────┘
       │
       ▼
┌─────────────┐
│   Uso       │ ← Consumo pelos usuários
└──────┬──────┘
       │
       ▼
┌─────────────┐
│ Manutenção  │ ← Atualizações e melhorias
└──────┬──────┘
       │
       ▼
┌─────────────┐
│ Arquivamento│ ← Movido para cold storage
└──────┬──────┘
       │
       ▼
┌─────────────┐
│  Descarte   │ ← Eliminação conforme política
└─────────────┘
```

### **Responsabilidades**

| Papel | Responsabilidades |
|-------|-------------------|
| **Data Owner** | Aprova classificação, políticas de acesso e retenção |
| **Data Steward** | Mantém metadados atualizados, garante qualidade |
| **Data Engineer** | Implementa pipelines, garante linhagem técnica |
| **Data Analyst** | Consome dados, reporta problemas de qualidade |
| **DPO (Data Protection Officer)** | Garante conformidade com LGPD |

---

**Próximo**: [4. Qualidade de Dados](../04_qualidade_dados/)
