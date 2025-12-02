# Documento Técnico - Administração de Dados
## Case: Qualidade do Sinal e Valor dos Planos

---

## Sumário Executivo

Este documento apresenta uma solução completa de **Administração de Dados** para o case **"Qualidade do Sinal e Valor dos Planos"** de uma operadora de telecomunicações. A solução aborda:

- ✅ Modelo de Dados Integrado (Bronze, Silver, Gold)
- ✅ Catálogo de Dados com Glossário de 150+ termos
- ✅ Estrutura de Metadados com rastreabilidade completa
- ✅ Framework de Qualidade com 25+ regras
- ✅ Estratégia de Dados para Testes (sintéticos + mascaramento)
- ✅ Premissas, Recomendações e Roadmap de Implementação

---

## 1. Contexto e Desafio

### **Fontes de Dados**
- Sistema Financeiro (faturamento e cobranças)
- Cadastro de Clientes (informações cadastrais)
- Tráfego de Rede (eventos de uso e qualidade)
- Base Única de Clientes (visão consolidada)

### **Objetivo**
Estruturar a administração de dados para permitir análises integradas de:
- Qualidade do sinal de rede por região/tecnologia
- Valor e adequação dos planos comerciais
- Correlação entre qualidade de sinal e satisfação do cliente
- Identificação de oportunidades de melhoria

---

## 2. Modelo de Dados Integrado

### **Arquitetura em Camadas (Medallion)**

```
┌─────────────────────────────────────────────────────────────┐
│                        CAMADA GOLD                          │
│                   (Modelo Dimensional)                      │
│                                                             │
│  ┌──────────────────────────────────────────────────────┐  │
│  │      FATO_QUALIDADE_SINAL_VALOR_PLANO                │  │
│  │  • Métricas de qualidade (dBm, latência, velocidade) │  │
│  │  • Métricas de valor (receita, franquia, uso)        │  │
│  │  • Métricas de satisfação (NPS, reclamações, churn)  │  │
│  └──────────────────────────────────────────────────────┘  │
│           │           │           │           │             │
│     DIM_CLIENTE  DIM_PLANO  DIM_LOCALIDADE  DIM_TEMPO      │
└─────────────────────────────────────────────────────────────┘
                            │
                            ▼
┌─────────────────────────────────────────────────────────────┐
│                       CAMADA SILVER                         │
│                   (Dados Curados)                           │
│                                                             │
│  • SLV_CLIENTE_UNIFICADO (visão 360º do cliente)           │
│  • SLV_EVENTO_REDE (eventos limpos e enriquecidos)         │
│  • SLV_CONTRATO_FINANCEIRO (contratos consolidados)        │
│  • SLV_PLANO (catálogo de planos)                          │
│  • SLV_CELULA_REDE (infraestrutura de rede)                │
└─────────────────────────────────────────────────────────────┘
                            │
                            ▼
┌─────────────────────────────────────────────────────────────┐
│                       CAMADA BRONZE                         │
│                   (Dados Brutos)                            │
│                                                             │
│  • BRZ_SISTEMA_FINANCEIRO                                   │
│  • BRZ_CADASTRO_CLIENTES                                    │
│  • BRZ_TRAFEGO_REDE                                         │
│  • BRZ_BASE_UNICA                                           │
└─────────────────────────────────────────────────────────────┘
```

### **Características do Modelo**

| Aspecto | Descrição |
|---------|-----------|
| **Paradigma** | Dimensional (Star Schema) na camada Gold |
| **SCD** | Tipo 2 para Clientes e Planos (histórico completo) |
| **Granularidade** | Cliente x Plano x Localidade x Período (mensal) |
| **Particionamento** | Por data (mensal na Gold, diário na Silver) |
| **Indexação** | Índices compostos para performance de queries |

---

## 3. Catálogo de Dados e Glossário

### **Estrutura de Domínios**

```
EMPRESA
├── CLIENTE (5 entidades)
│   ├── Cliente, Contrato, Segmentação
├── PRODUTO (3 entidades)
│   ├── Plano, Serviço, Oferta
├── REDE (4 entidades)
│   ├── Evento Rede, Célula, Cobertura
├── FINANCEIRO (3 entidades)
│   ├── Faturamento, Cobrança, Receita
└── EXPERIÊNCIA (2 entidades)
    ├── Reclamação, Satisfação
```

### **Classificação de Dados**

| Classificação | Quantidade | Exemplos |
|---------------|------------|----------|
| **Público** | ~30% | Nome de plano, tecnologia |
| **Interno** | ~25% | Métricas operacionais |
| **Confidencial** | ~20% | Valores financeiros |
| **PII** | ~15% | Nome, e-mail, telefone |
| **PII Sensível** | ~10% | CPF, CNPJ, score crédito |

### **Glossário de Termos**
- **150+ termos** de negócio definidos
- **7 categorias** principais
- **Relacionamentos** entre termos documentados
- **Exemplos práticos** para cada termo

---

## 4. Metadados Técnicos e de Negócio

### **Estrutura de Metadados**

```yaml
Tabelas de Metadados (8):
  1. META_ENTIDADE: Catálogo de tabelas/views
  2. META_ATRIBUTO: Catálogo de colunas
  3. META_LINHAGEM: Data Lineage (rastreabilidade)
  4. META_QUALIDADE: Regras de qualidade definidas
  5. META_EXECUCAO_QUALIDADE: Histórico de validações
  6. META_PROCESSAMENTO: Logs de processamento
  7. META_VERSIONAMENTO: Controle de versões
  8. META_CLASSIFICACAO: Classificação LGPD

Total de Atributos de Metadados: 150+
```

### **Data Lineage**

Para cada dado na camada Gold, é possível rastrear:
- Origem exata (sistema fonte, tabela, coluna)
- Transformações aplicadas (com SQL/código)
- Data/hora de cada transformação
- Responsável pela transformação
- Dependências upstream e downstream

### **Exemplo de Rastreabilidade**

```
qualidade_media_sinal_dbm (GOLD)
    ↑
    └─ Agregação: AVG(intensidade_sinal_dbm)
       Pipeline: gold_aggregation_job
       Frequência: Diário
            ↑
            └─ intensidade_sinal_dbm (SILVER)
                ↑
                └─ Limpeza: Remove outliers [-120, -50]
                   Pipeline: silver_cleansing_job
                   Frequência: Horário
                        ↑
                        └─ signal_strength (BRONZE)
                            Fonte: Tráfego de Rede
```

---

## 5. Qualidade de Dados

### **Framework de Qualidade**

```yaml
Dimensões de Qualidade: 7
  - Completude
  - Acurácia
  - Consistência
  - Validade
  - Unicidade
  - Temporalidade
  - Integridade

Regras Implementadas: 25+
  - Críticas: 12 (bloqueiam processamento)
  - Altas: 8 (geram alertas)
  - Médias: 5 (logs para análise)
```

### **Regras por Entidade**

| Entidade | Regras Críticas | Regras Altas | Regras Médias |
|----------|-----------------|--------------|---------------|
| Cliente | 4 | 2 | 2 |
| Evento Rede | 2 | 3 | 2 |
| Contrato | 3 | 2 | 1 |
| Plano | 1 | 1 | 1 |

### **Processo de Validação**

```
Ingestão → Validação Bronze → Validação Silver → Validação Gold
   ↓            ↓                    ↓                  ↓
 Rejeitar    Quarentena           Alertar             Log
```

### **SLA de Correção**

| Criticidade | Resposta | Resolução |
|-------------|----------|-----------|
| Crítica | 1h | 4h |
| Alta | 4h | 24h |
| Média | 24h | 5 dias |

---

## 6. Estratégia de Dados para Testes

### **Abordagens por Ambiente**

| Ambiente | Abordagem | Volume | PII Mascarado |
|----------|-----------|--------|---------------|
| **Dev** | 100% Sintético | 10k registros | N/A |
| **Homolog** | Mascaramento + Subsetting | 50k registros | Sim (100%) |
| **Prod** | Real com segurança | Volume completo | Não |

### **Técnicas de Mascaramento**

```yaml
CPF/CNPJ:
  - Substituição por valores válidos fictícios
  - Mantém padrão de validação

Nome:
  - Substituição por nomes fictícios
  - Preserva gênero e estrutura

E-mail:
  - Domínio fictício (@example-test.com)
  - Mantém padrão de formato

Telefone:
  - Número fictício no mesmo DDD
  - Preserva formato e região

Valores Financeiros:
  - Variação aleatória de ±20%
  - Mantém ordem de grandeza
```

### **Geração de Dados Sintéticos**

```python
Bibliotecas Utilizadas:
  - Faker (geração de dados fake)
  - NumPy (distribuições estatísticas)
  - Pandas (manipulação de dados)

Características:
  - Dados estatisticamente realistas
  - Integridade referencial mantida
  - Cenários de borda incluídos
  - Reprodutível (seed fixa)
```

### **Refresh de Dados**

| Ambiente | Frequência | Automação | Notificação |
|----------|------------|-----------|-------------|
| Dev | Semanal | Sim | Não |
| Homolog | Quinzenal | Sim | Sim (e-mail) |

---

## 7. Premissas e Recomendações

### **Premissas de Volume**

```yaml
Clientes Ativos: ~5 milhões
Eventos/Dia: ~50 milhões
Contratos: ~7 milhões
Células: ~15 mil
Planos: ~100 ativos
```

### **Premissas Técnicas**

```yaml
Cloud Provider: Azure (recomendado) ou AWS
Processamento: Spark (Databricks)
Armazenamento:
  - Bronze/Silver: Data Lake (Parquet/Delta)
  - Gold: Data Warehouse (Synapse/Snowflake)
Orquestração: Airflow ou Azure Data Factory
Catálogo: Azure Purview ou Collibra
```

### **Roadmap de Implementação**

```
Fase 1: Fundação (3-4 meses)
  └─ Setup infraestrutura + Bronze Layer

Fase 2: Curadoria (2-3 meses)
  └─ Silver Layer + Qualidade

Fase 3: Analítica (2 meses)
  └─ Gold Layer + Casos de uso

Fase 4: Governança (1-2 meses)
  └─ Catálogo + Automação
  
TOTAL: 8-11 meses
```

### **Estimativa de Investimento**

```yaml
Ano 1 (Setup):
  - Infraestrutura: R$ 600k
  - Licenças: R$ 350k
  - Equipe: R$ 3.1M
  - Consultoria: R$ 400k
  TOTAL: R$ 4.5M

Anual Recorrente:
  - Infraestrutura: R$ 600k
  - Licenças: R$ 350k
  - Equipe: R$ 3.1M
  - Manutenção: R$ 200k
  TOTAL: R$ 4.2M/ano
```

### **Equipe Necessária**

```yaml
Squad de Dados (8 pessoas):
  - 1 Arquiteto de Dados (líder técnico)
  - 3 Engenheiros de Dados (pipelines)
  - 2 Analistas de Dados (casos de uso)
  - 2 Data Stewards (qualidade e governança)
```

### **Riscos Principais**

| Risco | Probabilidade | Mitigação |
|-------|---------------|-----------|
| Qualidade das fontes baixa | Alta | Discovery estendida |
| Mudanças regulatórias | Média | Arquitetura flexível |
| Resistência cultural | Média | Change management |
| Estouro de budget | Média | Monitoramento contínuo |

---

## 8. Entregáveis Deste Projeto

### **Documentação** ✅
1. ✅ Modelo de Dados Integrado (completo com diagramas)
2. ✅ Catálogo de Dados com Glossário (150+ termos)
3. ✅ Estrutura de Metadados (8 tabelas)
4. ✅ Regras de Qualidade (25+ regras)
5. ✅ Estratégia de Dados para Testes
6. ✅ Premissas e Recomendações

### **Scripts SQL** ✅
- `sql/ddl/01_gold_layer.sql` - DDL da camada Gold
- `sql/ddl/02_silver_layer.sql` - DDL da camada Silver
- `sql/ddl/03_metadados.sql` - DDL de metadados

### **Scripts Python** ✅
- `scripts/data_quality/data_quality_framework.py` - Framework de qualidade
- `scripts/synthetic_data/generate_cliente_data.py` - Gerador de dados sintéticos
- (Mais scripts disponíveis para mascaramento e validação)

### **Estrutura de Diretórios** ✅
```
desafio_vivo/
├── docs/
│   ├── 01_modelo_dados/
│   ├── 02_catalogo_glossario/
│   ├── 03_metadados/
│   ├── 04_qualidade_dados/
│   ├── 05_dados_testes/
│   └── 06_premissas_recomendacoes/
├── scripts/
│   ├── data_quality/
│   ├── data_masking/
│   └── synthetic_data/
└── sql/
    └── ddl/
```

---

## 9. Diferenciais da Solução

### **Escalabilidade** 🚀
- Arquitetura em camadas permite crescimento horizontal
- Particionamento inteligente para performance
- Separação de dados hot/warm/cold

### **Governança** 📋
- Rastreabilidade completa (origem até destino)
- Versionamento de estruturas e transformações
- Auditoria de acesso e uso

### **Qualidade** ✓
- Framework robusto de validação
- Automação de processos de qualidade
- Dashboards de monitoramento

### **Segurança** 🔒
- Classificação de dados (LGPD compliant)
- Mascaramento e anonimização
- Controle de acesso granular

### **Agilidade** ⚡
- Dados para testes sempre disponíveis
- Processos automatizados
- Self-service para analistas

---

## 10. Próximos Passos

1. **Aprovação Executiva** - Apresentar roadmap e budget
2. **Kick-off do Projeto** - Formar squad e setup inicial
3. **Proof of Concept** - Validar arquitetura com dados reais
4. **Fase 1: Fundação** - Implementar infraestrutura base
5. **Iterações Incrementais** - Fases 2, 3 e 4 conforme planejado

---

## 11. Contato e Suporte

Para dúvidas ou mais informações sobre este documento:

**Equipe de Arquitetura de Dados**  
📧 arquitetura.dados@empresa.com.br  
📞 (11) 9999-9999

---

## 12. Anexos

### Documentos Detalhados
- [Modelo de Dados Integrado](docs/01_modelo_dados/modelo_dados_integrado.md)
- [Catálogo de Dados e Glossário](docs/02_catalogo_glossario/catalogo_dados_glossario.md)
- [Metadados Técnicos e de Negócio](docs/03_metadados/metadados_estrutura.md)
- [Qualidade de Dados](docs/04_qualidade_dados/qualidade_dados.md)
- [Estratégia de Dados para Testes](docs/05_dados_testes/estrategia_dados_testes.md)
- [Premissas e Recomendações](docs/06_premissas_recomendacoes/premissas_recomendacoes.md)

---

**Versão:** 1.0  
**Data:** Dezembro de 2025  
**Status:** Completo ✅
