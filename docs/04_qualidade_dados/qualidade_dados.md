# 4. Qualidade de Dados
## Case: Qualidade do Sinal e Valor dos Planos

---

## 4.1 Visão Geral

A qualidade de dados é fundamental para garantir que as análises e decisões baseadas nos dados sejam confiáveis. Este documento define as **dimensões de qualidade**, **regras de validação**, **processos de enriquecimento** e **estratégias de monitoramento**.

---

## 4.2 Dimensões de Qualidade de Dados

### **Framework de Qualidade**

```
┌─────────────────────────────────────────────────────────┐
│         DIMENSÕES DE QUALIDADE DE DADOS                 │
├─────────────────────────────────────────────────────────┤
│                                                         │
│  1. COMPLETUDE      │  Dados estão completos?          │
│  2. ACURÁCIA        │  Dados estão corretos?           │
│  3. CONSISTÊNCIA    │  Dados são consistentes?         │
│  4. VALIDADE        │  Dados seguem regras/formatos?   │
│  5. UNICIDADE       │  Dados estão sem duplicatas?     │
│  6. TEMPORALIDADE   │  Dados estão atualizados?        │
│  7. INTEGRIDADE     │  Relacionamentos preservados?    │
│                                                         │
└─────────────────────────────────────────────────────────┘
```

---

## 4.3 Regras de Qualidade por Entidade

### **ENTIDADE: CLIENTE**

#### **Regra DQ-CLI-001: Completude de Dados Obrigatórios**
```yaml
Dimensão: Completude
Criticidade: Crítica
Descrição: Todos os campos obrigatórios devem estar preenchidos
Campos: cpf_cnpj, nome_completo, tipo_pessoa, data_cadastro, status
Validação SQL:
  SELECT COUNT(*) as total_invalidos
  FROM silver.slv_cliente_unificado
  WHERE cpf_cnpj IS NULL 
     OR nome_completo IS NULL
     OR tipo_pessoa IS NULL
     OR data_cadastro IS NULL
     OR status IS NULL
Ação em Falha: Rejeitar registro
Frequência: Tempo real (CDC) / Diário (batch)
```

#### **Regra DQ-CLI-002: Validação de CPF**
```yaml
Dimensão: Validade
Criticidade: Crítica
Descrição: CPF deve ser válido (11 dígitos e passar no algoritmo de validação)
Campo: cpf_cnpj
Validação SQL:
  SELECT COUNT(*) as total_invalidos
  FROM silver.slv_cliente_unificado
  WHERE tipo_pessoa = 'PF'
    AND (LENGTH(cpf_cnpj) <> 11 
         OR NOT validar_cpf(cpf_cnpj))
Ação em Falha: Rejeitar registro
Frequência: Tempo real
```

#### **Regra DQ-CLI-003: Validação de CNPJ**
```yaml
Dimensão: Validade
Criticidade: Crítica
Descrição: CNPJ deve ser válido (14 dígitos e passar no algoritmo de validação)
Campo: cpf_cnpj
Validação SQL:
  SELECT COUNT(*) as total_invalidos
  FROM silver.slv_cliente_unificado
  WHERE tipo_pessoa = 'PJ'
    AND (LENGTH(cpf_cnpj) <> 14 
         OR NOT validar_cnpj(cpf_cnpj))
Ação em Falha: Rejeitar registro
Frequência: Tempo real
```

#### **Regra DQ-CLI-004: Unicidade de CPF/CNPJ**
```yaml
Dimensão: Unicidade
Criticidade: Alta
Descrição: Não deve haver CPF/CNPJ duplicados ativos
Campo: cpf_cnpj
Validação SQL:
  SELECT cpf_cnpj, COUNT(*) as qtd
  FROM silver.slv_cliente_unificado
  WHERE status = 'Ativo'
  GROUP BY cpf_cnpj
  HAVING COUNT(*) > 1
Ação em Falha: Alertar + Processo de deduplicação
Frequência: Diário
```

#### **Regra DQ-CLI-005: Formato de E-mail**
```yaml
Dimensão: Validade
Criticidade: Média
Descrição: E-mail deve estar em formato válido
Campo: email_principal
Validação SQL:
  SELECT COUNT(*) as total_invalidos
  FROM silver.slv_cliente_unificado
  WHERE email_principal IS NOT NULL
    AND email_principal !~ '^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Z|a-z]{2,}$'
Ação em Falha: Alertar + Quarentena
Frequência: Diário
```

#### **Regra DQ-CLI-006: Score de Crédito em Range Válido**
```yaml
Dimensão: Validade
Criticidade: Média
Descrição: Score de crédito deve estar entre 0 e 1000
Campo: score_credito
Validação SQL:
  SELECT COUNT(*) as total_invalidos
  FROM silver.slv_cliente_unificado
  WHERE score_credito IS NOT NULL
    AND (score_credito < 0 OR score_credito > 1000)
Ação em Falha: Alertar + Correção automática (NULL)
Frequência: Diário
```

---

### **ENTIDADE: EVENTO_REDE**

#### **Regra DQ-EVT-001: Intensidade de Sinal em Range Válido**
```yaml
Dimensão: Validade
Criticidade: Alta
Descrição: Intensidade do sinal deve estar entre -120 e -50 dBm
Campo: intensidade_sinal_dbm
Validação SQL:
  SELECT COUNT(*) as total_invalidos
  FROM silver.slv_evento_rede
  WHERE intensidade_sinal_dbm IS NOT NULL
    AND (intensidade_sinal_dbm < -120 OR intensidade_sinal_dbm > -50)
Ação em Falha: Rejeitar ou marcar como outlier
Frequência: Tempo real
```

#### **Regra DQ-EVT-002: Velocidade de Download Razoável**
```yaml
Dimensão: Validade / Acurácia
Criticidade: Média
Descrição: Velocidade de download não deve exceder limites tecnológicos
Campo: velocidade_download_mbps
Validação SQL:
  SELECT COUNT(*) as total_invalidos
  FROM silver.slv_evento_rede
  WHERE velocidade_download_mbps > 
    CASE tecnologia
      WHEN '3G' THEN 42
      WHEN '4G' THEN 1000
      WHEN '5G' THEN 10000
      ELSE 1000
    END
Ação em Falha: Alertar + Análise
Frequência: Diário
```

#### **Regra DQ-EVT-003: Completude de Dados de Geolocalização**
```yaml
Dimensão: Completude
Criticidade: Média
Descrição: Eventos devem ter coordenadas geográficas válidas
Campos: latitude, longitude
Validação SQL:
  SELECT COUNT(*) as total_invalidos
  FROM silver.slv_evento_rede
  WHERE (latitude IS NULL OR longitude IS NULL)
     OR (latitude < -90 OR latitude > 90)
     OR (longitude < -180 OR longitude > 180)
Ação em Falha: Alertar (não bloquear)
Frequência: Diário
```

#### **Regra DQ-EVT-004: Consistência de Tecnologia e Velocidade**
```yaml
Dimensão: Consistência
Criticidade: Baixa
Descrição: Velocidade deve ser compatível com tecnologia
Campos: tecnologia, velocidade_download_mbps
Validação SQL:
  SELECT COUNT(*) as total_invalidos
  FROM silver.slv_evento_rede
  WHERE (tecnologia = '3G' AND velocidade_download_mbps > 50)
     OR (tecnologia = '4G' AND velocidade_download_mbps > 1000)
Ação em Falha: Log para análise
Frequência: Semanal
```

#### **Regra DQ-EVT-005: Integridade Referencial - Cliente**
```yaml
Dimensão: Integridade
Criticidade: Crítica
Descrição: Todo evento deve referenciar um cliente válido
Campo: id_cliente
Validação SQL:
  SELECT COUNT(*) as total_invalidos
  FROM silver.slv_evento_rede e
  WHERE NOT EXISTS (
    SELECT 1 FROM silver.slv_cliente_unificado c
    WHERE c.id_cliente = e.id_cliente
  )
Ação em Falha: Rejeitar registro
Frequência: Tempo real
```

---

### **ENTIDADE: CONTRATO_FINANCEIRO**

#### **Regra DQ-CTR-001: Valor do Plano Positivo**
```yaml
Dimensão: Validade
Criticidade: Crítica
Descrição: Valor do plano deve ser maior que zero
Campo: valor_plano
Validação SQL:
  SELECT COUNT(*) as total_invalidos
  FROM silver.slv_contrato_financeiro
  WHERE valor_plano IS NULL OR valor_plano <= 0
Ação em Falha: Rejeitar registro
Frequência: Tempo real
```

#### **Regra DQ-CTR-002: Data de Ativação Não Futura**
```yaml
Dimensão: Temporalidade
Criticidade: Alta
Descrição: Data de ativação não pode ser futura
Campo: data_ativacao
Validação SQL:
  SELECT COUNT(*) as total_invalidos
  FROM silver.slv_contrato_financeiro
  WHERE data_ativacao > CURRENT_DATE
Ação em Falha: Rejeitar registro
Frequência: Diário
```

#### **Regra DQ-CTR-003: Consistência de Datas**
```yaml
Dimensão: Consistência
Criticidade: Alta
Descrição: Data de cancelamento deve ser posterior à data de ativação
Campos: data_ativacao, data_cancelamento
Validação SQL:
  SELECT COUNT(*) as total_invalidos
  FROM silver.slv_contrato_financeiro
  WHERE data_cancelamento IS NOT NULL
    AND data_cancelamento < data_ativacao
Ação em Falha: Rejeitar registro
Frequência: Diário
```

#### **Regra DQ-CTR-004: Status e Data de Cancelamento Consistentes**
```yaml
Dimensão: Consistência
Criticidade: Média
Descrição: Contrato cancelado deve ter data de cancelamento
Campos: status_contrato, data_cancelamento
Validação SQL:
  SELECT COUNT(*) as total_invalidos
  FROM silver.slv_contrato_financeiro
  WHERE (status_contrato = 'Cancelado' AND data_cancelamento IS NULL)
     OR (status_contrato IN ('Ativo', 'Suspenso') AND data_cancelamento IS NOT NULL)
Ação em Falha: Alertar + Correção
Frequência: Diário
```

#### **Regra DQ-CTR-005: Dias de Atraso Coerente com Status**
```yaml
Dimensão: Consistência
Criticidade: Média
Descrição: Dias de atraso deve ser zero se pagamento está pago
Campos: status_pagamento, dias_atraso
Validação SQL:
  SELECT COUNT(*) as total_invalidos
  FROM silver.slv_contrato_financeiro
  WHERE status_pagamento = 'Pago' AND dias_atraso > 0
Ação em Falha: Alertar + Correção
Frequência: Diário
```

---

### **ENTIDADE: PLANO**

#### **Regra DQ-PLN-001: Franquia Compatível com Flag Ilimitado**
```yaml
Dimensão: Consistência
Criticidade: Média
Descrição: Se flag_dados_ilimitados = TRUE, franquia deve ser NULL ou 0
Campos: flag_dados_ilimitados, franquia_dados_gb
Validação SQL:
  SELECT COUNT(*) as total_invalidos
  FROM silver.slv_plano
  WHERE flag_dados_ilimitados = TRUE 
    AND franquia_dados_gb IS NOT NULL 
    AND franquia_dados_gb > 0
Ação em Falha: Alertar + Correção
Frequência: Sob demanda (alterações de planos)
```

#### **Regra DQ-PLN-002: Unicidade de Nome do Plano**
```yaml
Dimensão: Unicidade
Criticidade: Alta
Descrição: Não deve haver planos ativos com mesmo nome
Campo: nome_plano
Validação SQL:
  SELECT nome_plano, COUNT(*) as qtd
  FROM silver.slv_plano
  WHERE status_plano = 'Ativo'
  GROUP BY nome_plano
  HAVING COUNT(*) > 1
Ação em Falha: Alertar
Frequência: Sob demanda
```

---

## 4.4 Enriquecimento de Dados

### **Processos de Enriquecimento**

#### **1. Enriquecimento Geográfico**
```yaml
Fonte: Eventos de Rede
Processo: Geocodificação reversa
Descrição: A partir de latitude/longitude, enriquecer com CEP, cidade, bairro, UF
Ferramenta: API de geolocalização (Google Maps API, OpenStreetMap)
Frequência: Batch diário
Tabela Destino: slv_evento_rede (campos de localização)
```

#### **2. Enriquecimento de Score de Crédito**
```yaml
Fonte: Cliente
Processo: Consulta a bureau de crédito externo
Descrição: Atualização periódica de score e classificação de crédito
Fonte Externa: Serasa, Boa Vista SCPC
Frequência: Mensal ou sob demanda
Tabela Destino: slv_cliente_unificado (score_credito, classificacao_credito)
Conformidade: Requer consentimento do cliente (LGPD)
```

#### **3. Enriquecimento de Qualidade do Sinal**
```yaml
Fonte: Eventos de Rede
Processo: Classificação qualitativa do sinal
Descrição: Converter dBm em classificação (Excelente/Bom/Regular/Ruim)
Regra:
  - Excelente: >= -70 dBm
  - Bom: -70 a -85 dBm
  - Regular: -85 a -100 dBm
  - Ruim: < -100 dBm
Frequência: Tempo real (no processamento)
Tabela Destino: slv_evento_rede (qualidade_sinal)
```

#### **4. Cálculo de Indicadores de Risco (Churn)**
```yaml
Fonte: Múltiplas (Cliente, Contrato, Eventos, Reclamações)
Processo: Machine Learning (modelo preditivo)
Descrição: Calcular probabilidade de churn do cliente
Features:
  - Tempo de relacionamento
  - Qualidade média do sinal
  - Quantidade de reclamações
  - Histórico de pagamentos
  - Taxa de uso da franquia
Frequência: Semanal
Tabela Destino: gold.fato_qualidade_sinal_valor_plano (churn_risk_score)
```

#### **5. Enriquecimento de NPS (Net Promoter Score)**
```yaml
Fonte: Pesquisas de Satisfação, Reclamações
Processo: Consolidação e cálculo de NPS
Descrição: Calcular NPS baseado em pesquisas e avaliações
Fórmula: % Promotores (9-10) - % Detratores (0-6)
Frequência: Mensal
Tabela Destino: gold.fato_qualidade_sinal_valor_plano (satisfacao_cliente_nps)
```

---

## 4.5 Monitoramento de Qualidade

### **Dashboards de Qualidade**

#### **Dashboard 1: Visão Geral de Qualidade**
```
Métricas:
- % de conformidade geral
- Regras com falha nas últimas 24h
- Entidades com maior % de falhas
- Tendência de qualidade (últimos 30 dias)
- Top 10 regras mais violadas
```

#### **Dashboard 2: Qualidade por Entidade**
```
Métricas por Entidade:
- Total de registros
- % de registros válidos
- % de registros em quarentena
- % de registros rejeitados
- Última execução de validação
- Regras aplicadas e status
```

#### **Dashboard 3: Data Lineage e Impacto**
```
Visualizações:
- Mapa de linhagem de dados
- Impacto de falhas de qualidade (downstream)
- Tempo de resolução de problemas
- Entidades mais dependentes
```

---

## 4.6 Processos de Correção

### **Workflow de Tratamento de Problemas de Qualidade**

```
┌──────────────────────┐
│ Detectar Problema    │ ← Regra de qualidade falha
└──────────┬───────────┘
           │
           ▼
┌──────────────────────┐
│ Classificar          │ ← Avaliar criticidade e impacto
└──────────┬───────────┘
           │
           ▼
┌──────────────────────┐
│ Isolar / Quarentena  │ ← Mover registros inválidos
└──────────┬───────────┘
           │
           ▼
┌──────────────────────┐
│ Notificar Steward    │ ← Alertar responsável
└──────────┬───────────┘
           │
           ▼
┌──────────────────────┐
│ Investigar Causa     │ ← Análise da causa raiz
└──────────┬───────────┘
           │
           ▼
┌──────────────────────┐
│ Corrigir Dados       │ ← Aplicar correções
└──────────┬───────────┘
           │
           ▼
┌──────────────────────┐
│ Revalidar            │ ← Executar regras novamente
└──────────┬───────────┘
           │
           ▼
┌──────────────────────┐
│ Promover para Prod   │ ← Mover para camada destino
└──────────────────────┘
```

### **SLA de Correção**

| Criticidade | Tempo de Resposta | Tempo de Resolução |
|-------------|-------------------|-------------------|
| **Crítica** | 1 hora | 4 horas |
| **Alta** | 4 horas | 24 horas |
| **Média** | 24 horas | 5 dias |
| **Baixa** | 5 dias | 15 dias |

---

## 4.7 Implementação - Scripts Python

Ver scripts em:
- `scripts/data_quality/validate_cliente.py`
- `scripts/data_quality/validate_evento_rede.py`
- `scripts/data_quality/data_quality_framework.py`

---

## 4.8 Métricas de Sucesso

### **KPIs de Qualidade de Dados**

| KPI | Meta | Medição |
|-----|------|---------|
| **Taxa de Conformidade Geral** | >= 98% | % registros que passam em todas as validações |
| **Tempo Médio de Detecção** | <= 15 min | Tempo entre problema ocorrer e ser detectado |
| **Tempo Médio de Resolução** | <= 4h (crítico) | Tempo entre detecção e correção |
| **% de Dados em Quarentena** | <= 0.5% | % de registros em quarentena |
| **Taxa de Rejeição** | <= 0.1% | % de registros rejeitados |
| **Disponibilidade de Dados** | >= 99.9% | % de tempo que dados estão acessíveis |

---

**Próximo**: [5. Dados para Testes](../05_dados_testes/)
