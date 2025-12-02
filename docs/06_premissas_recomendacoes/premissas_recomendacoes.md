# 6. Premissas e Recomendações
## Case: Qualidade do Sinal e Valor dos Planos

---

## 6.1 Premissas Utilizadas

### **6.1.1 Premissas de Negócio**

#### **Volume de Dados**
```yaml
Clientes Ativos: ~5 milhões
Eventos de Rede/Dia: ~50 milhões
Contratos Ativos: ~7 milhões (considerando múltiplas linhas)
Células de Rede: ~15 mil
Planos Comerciais: ~100 ativos, ~300 históricos
```

#### **Fontes de Dados**
```yaml
Premissa: As 4 fontes internas estão disponíveis e acessíveis:
  - Sistema Financeiro: Dados transacionais de faturamento
  - Cadastro de Clientes: Master data de clientes
  - Tráfego de Rede: Eventos em tempo real de uso da rede
  - Base Única de Clientes: Visão consolidada já existente
  
Formato das Fontes:
  - Sistema Financeiro: Oracle Database
  - Cadastro de Clientes: SQL Server
  - Tráfego de Rede: Arquivos Parquet em Data Lake
  - Base Única: PostgreSQL
```

#### **Qualidade de Sinal**
```yaml
Faixa de Medição: -120 dBm a -50 dBm
Tecnologias Suportadas: 3G, 4G, 5G
Classificação:
  - Excelente: >= -70 dBm
  - Bom: -70 a -85 dBm
  - Regular: -85 a -100 dBm
  - Ruim: < -100 dBm
```

#### **Estrutura de Planos**
```yaml
Tipos: Pós-pago, Pré-pago, Controle
Categorias: Individual, Família, Empresarial
Tecnologias: 3G, 4G, 5G
Franquias: 5GB a Ilimitado (dados)
Valores: R$ 29,90 a R$ 499,90
```

#### **Ciclo de Faturamento**
```yaml
Periodicidade: Mensal
Dias de Vencimento: Variável por contrato (dia 1-28)
Período de Cobrança: Mês anterior completo
Período de Análise: Últimos 12 meses (rolling)
```

---

### **6.1.2 Premissas Técnicas**

#### **Infraestrutura**
```yaml
Ambiente de Processamento: Cloud (Azure/AWS)
Armazenamento:
  - Bronze: Data Lake (Parquet)
  - Silver: Data Lake (Delta Lake)
  - Gold: Data Warehouse (Synapse/Snowflake)
  
Capacidade de Armazenamento:
  - Bronze: Retenção de 60 dias
  - Silver: Retenção de 36 meses
  - Gold: Retenção de 60 meses
  
Processamento:
  - Batch: Databricks/Spark
  - Streaming: Azure Stream Analytics / Kafka
```

#### **Frequência de Atualização**
```yaml
Bronze Layer:
  - Eventos de Rede: Streaming (latência < 5 min)
  - Cadastro de Clientes: CDC (Change Data Capture)
  - Financeiro: Diário (carga incremental)
  - Base Única: Diário
  
Silver Layer:
  - Processamento: A cada 1 hora (micro-batches)
  
Gold Layer:
  - Fatos e Dimensões: Diário (após carga Silver)
```

#### **Performance**
```yaml
SLA de Processamento:
  - Bronze: 99.5% de disponibilidade
  - Silver: 99% de disponibilidade
  - Gold: 99.9% de disponibilidade
  
Latência Máxima:
  - Bronze para Silver: 1 hora
  - Silver para Gold: 4 horas
  - End-to-end: 6 horas
```

---

### **6.1.3 Premissas de Segurança e Conformidade**

#### **LGPD**
```yaml
Dados Pessoais Identificados:
  - Sensíveis: CPF/CNPJ, Score de Crédito
  - Não Sensíveis: Nome, E-mail, Telefone, Endereço
  
Base Legal: Execução de contrato
Consentimento: Não necessário para dados contratuais
Direitos do Titular: Implementar CRUD completo
Retenção: 5 anos após término do relacionamento
```

#### **Classificação de Segurança**
```yaml
Níveis Definidos:
  - Público: Dados não sensíveis
  - Interno: Dados operacionais
  - Confidencial: Dados financeiros
  - PII: Dados pessoais
  - PII Sensível: CPF, CNPJ, Score
```

---

### **6.1.4 Premissas de Governança**

#### **Papéis e Responsabilidades**
```yaml
Data Owners:
  - Diretoria de Cliente (Domínio Cliente)
  - Diretoria de Produtos (Domínio Produto)
  - Diretoria de Tecnologia (Domínio Rede)
  - Diretoria Financeira (Domínio Financeiro)
  
Data Stewards:
  - Gerentes de área responsáveis pela qualidade
  - Reportam aos Data Owners
  
DPO (Data Protection Officer):
  - Responsável por conformidade LGPD
```

#### **Processos de Aprovação**
```yaml
Mudanças Estruturais:
  - Aprovação: Data Owner + Arquitetura de Dados
  - Lead Time: 5 dias úteis (Dev), 10 dias (Prod)
  
Novas Regras de Qualidade:
  - Aprovação: Data Steward
  - Lead Time: 2 dias úteis
  
Acesso a Dados:
  - Aprovação: Data Owner + Segurança
  - Lead Time: 3 dias úteis
```

---

## 6.2 Recomendações Gerais

### **6.2.1 Implementação em Fases**

#### **Fase 1: Fundação (3-4 meses)**
```yaml
Objetivo: Estabelecer infraestrutura base

Entregas:
  - Configuração de ambiente Cloud (Data Lake + DW)
  - Implementação Bronze Layer (ingestão das 4 fontes)
  - Setup de ferramentas de orquestração (Airflow/ADF)
  - Catálogo de Metadados básico
  - Políticas de segurança e acesso
  
Equipe Necessária:
  - 2 Engenheiros de Dados
  - 1 Arquiteto de Dados
  - 1 Analista de Segurança
  
Riscos:
  - Atrasos em aprovações de cloud
  - Complexidade de integração com fontes legadas
```

#### **Fase 2: Curadoria (2-3 meses)**
```yaml
Objetivo: Implementar camada Silver com qualidade

Entregas:
  - Silver Layer completa (todas entidades curadas)
  - Framework de Qualidade de Dados operacional
  - Linhagem de dados (Data Lineage) documentada
  - Processos de enriquecimento implementados
  - Dashboard de monitoramento de qualidade
  
Equipe Necessária:
  - 3 Engenheiros de Dados
  - 2 Data Stewards
  - 1 Analista de Qualidade
  
Riscos:
  - Qualidade das fontes inferior ao esperado
  - Regras de negócio complexas/desconhecidas
```

#### **Fase 3: Modelagem Analítica (2 meses)**
```yaml
Objetivo: Criar camada Gold com modelo dimensional

Entregas:
  - Gold Layer com Fato e Dimensões
  - Processos de agregação otimizados
  - Views analíticas e cubos OLAP
  - Documentação completa do modelo
  - Primeiros casos de uso implementados
  
Equipe Necessária:
  - 2 Engenheiros de Dados
  - 2 Analistas de Dados
  - 1 Especialista de BI
  
Riscos:
  - Performance inadequada em agregações
  - Mudanças de requisitos durante desenvolvimento
```

#### **Fase 4: Governança e Automação (1-2 meses)**
```yaml
Objetivo: Estabelecer governança completa

Entregas:
  - Catálogo de Dados completo (Purview/Collibra)
  - Processos automatizados de qualidade
  - Alertas e notificações configurados
  - Dados para testes provisionados
  - Treinamentos realizados
  
Equipe Necessária:
  - 1 Especialista em Governança
  - 1 Engenheiro de Dados
  - 2 Data Stewards
  
Riscos:
  - Resistência cultural à governança
  - Complexidade de ferramentas enterprise
```

---

### **6.2.2 Arquitetura e Tecnologia**

#### **Stack Tecnológico Recomendado (Azure)**
```yaml
Ingestão:
  - Azure Data Factory (orquestração)
  - Azure Event Hubs (streaming)
  
Armazenamento:
  - Azure Data Lake Storage Gen2 (Bronze/Silver)
  - Azure Synapse Analytics (Gold)
  
Processamento:
  - Azure Databricks (transformações Spark)
  - Azure Stream Analytics (real-time)
  
Governança:
  - Azure Purview (catálogo e linhagem)
  - Microsoft Defender for Cloud (segurança)
  
BI e Visualização:
  - Power BI (dashboards)
  - Azure Analysis Services (cubos OLAP)
```

#### **Stack Tecnológico Alternativo (AWS)**
```yaml
Ingestão:
  - AWS Glue (orquestração)
  - Amazon Kinesis (streaming)
  
Armazenamento:
  - Amazon S3 (Bronze/Silver)
  - Amazon Redshift (Gold)
  
Processamento:
  - AWS EMR / Databricks on AWS
  - Amazon Kinesis Analytics
  
Governança:
  - AWS Glue Data Catalog
  - AWS Lake Formation (segurança)
  
BI e Visualização:
  - Amazon QuickSight
  - Tableau / Looker
```

---

### **6.2.3 Qualidade de Dados**

#### **Recomendações de Implementação**
```yaml
1. Começar com Regras Críticas:
   - Priorizar validações que bloqueiam processamento
   - Implementar em camada Bronze primeiro
   
2. Automatização Gradual:
   - Iniciar com validações manuais/on-demand
   - Evoluir para automação completa
   
3. Feedback Loop:
   - Estabelecer canal direto com Data Stewards
   - Revisar regras mensalmente
   
4. Métricas e KPIs:
   - Dashboard executivo de qualidade
   - Alertas automáticos para degradação
   
5. Cultura de Qualidade:
   - Treinamentos regulares
   - Incentivos para manutenção da qualidade
```

---

### **6.2.4 Dados para Testes**

#### **Melhores Práticas**
```yaml
1. Ambientes Separados:
   - Dev: Dados 100% sintéticos
   - Homolog: Mascaramento + subsetting
   - Prod: Dados reais com segurança reforçada
   
2. Automação de Refresh:
   - Jobs agendados semanalmente
   - Notificação automática da equipe
   - Validação de qualidade pós-carga
   
3. Documentação:
   - Catálogo de cenários cobertos
   - Guia de uso dos dados de teste
   - Limitações conhecidas
   
4. Conformidade:
   - Termos de uso assinados
   - Auditoria de acesso
   - Revisão trimestral de processos
```

---

### **6.2.5 Metadados e Catálogo**

#### **Implementação do Catálogo**
```yaml
Fase 1 - Setup Inicial:
  - Escolha da ferramenta (Purview/Collibra)
  - Integração com fontes de dados
  - Descoberta automática (crawlers)
  
Fase 2 - Enriquecimento:
  - Adicionar metadados de negócio manualmente
  - Definir proprietários e stewards
  - Documentar glossário de termos
  
Fase 3 - Manutenção:
  - Processo de atualização contínua
  - Revisão trimestral de metadados
  - Feedback dos consumidores de dados
```

---

### **6.2.6 Segurança e Compliance**

#### **Controles Recomendados**
```yaml
Controle de Acesso:
  - RBAC (Role-Based Access Control)
  - Princípio do menor privilégio
  - Revisão semestral de acessos
  
Criptografia:
  - Em repouso: AES-256
  - Em trânsito: TLS 1.2+
  - Chaves gerenciadas por Key Vault
  
Auditoria:
  - Logs de acesso a dados sensíveis
  - Retenção de logs: 2 anos
  - Alertas para acessos anômalos
  
LGPD:
  - Mapeamento completo de dados pessoais
  - Processos de exercício de direitos (CRUD)
  - DPO designado e atuante
  - RIPD (Relatório de Impacto) elaborado
```

---

## 6.3 Roadmap de Evolução

### **Curto Prazo (6-12 meses)**
```yaml
- Consolidar fontes de dados internas
- Estabelecer processos de qualidade
- Implementar primeiros casos de uso de BI
- Treinar equipes em novas ferramentas
- Documentar processos e procedimentos
```

### **Médio Prazo (1-2 anos)**
```yaml
- Integrar fontes de dados externas (redes sociais, clima, etc)
- Implementar modelos de Machine Learning:
  - Predição de churn
  - Otimização de rede
  - Precificação dinâmica
- Avançar para Data Mesh (domínios descentralizados)
- Self-service analytics para usuários de negócio
- Real-time analytics para casos de uso críticos
```

### **Longo Prazo (2-3 anos)**
```yaml
- Monetização de dados (data as a product)
- IA Generativa para insights automáticos
- DataOps maduro com CI/CD completo
- Cultura data-driven consolidada
- Benchmarking com mercado (referência de qualidade)
```

---

## 6.4 Estimativa de Custos

### **Investimento Inicial (12 meses)**
```yaml
Infraestrutura Cloud:
  - Compute: R$ 30k/mês
  - Storage: R$ 15k/mês
  - Rede: R$ 5k/mês
  - Total Anual: ~R$ 600k

Licenças de Software:
  - Ferramenta de Catálogo (Purview/Collibra): R$ 200k/ano
  - BI Tool (Power BI Premium): R$ 100k/ano
  - Outras ferramentas: R$ 50k/ano
  - Total: ~R$ 350k

Equipe (Squad dedicado):
  - 3 Engenheiros de Dados: R$ 40k/mês cada
  - 2 Analistas de Dados: R$ 25k/mês cada
  - 1 Arquiteto de Dados: R$ 50k/mês
  - 2 Data Stewards: R$ 20k/mês cada
  - Total Mensal: R$ 260k
  - Total Anual: ~R$ 3.1M

Consultoria e Treinamento:
  - Consultoria de Implementação: R$ 300k
  - Treinamentos: R$ 100k
  - Total: ~R$ 400k

TOTAL ESTIMADO ANO 1: ~R$ 4.5M
```

### **Custo Recorrente (a partir do ano 2)**
```yaml
- Infraestrutura: R$ 600k/ano
- Licenças: R$ 350k/ano
- Equipe: R$ 3.1M/ano
- Manutenção: R$ 200k/ano

TOTAL ANUAL RECORRENTE: ~R$ 4.2M
```

---

## 6.5 Riscos e Mitigações

| Risco | Probabilidade | Impacto | Mitigação |
|-------|---------------|---------|-----------|
| **Qualidade das fontes inferior ao esperado** | Alta | Alto | Fase de discovery estendida, investimento em limpeza |
| **Mudanças regulatórias (LGPD)** | Média | Alto | Arquitetura flexível, DPO envolvido desde início |
| **Resistência cultural à governança** | Média | Médio | Change management, treinamentos, quick wins |
| **Complexidade técnica subestimada** | Média | Alto | Proof of Concept, fases incrementais |
| **Falta de skills na equipe** | Alta | Médio | Contratação, treinamentos, mentoria |
| **Estouro de budget cloud** | Média | Médio | Monitoramento contínuo, alertas de custo, otimizações |
| **Performance inadequada** | Média | Alto | Testes de carga, otimização desde design |
| **Dependência de fornecedores** | Baixa | Alto | Multi-cloud strategy (longo prazo) |

---

## 6.6 Critérios de Sucesso

### **Quantitativos**
```yaml
- Redução de 50% no tempo de geração de relatórios
- 98% de conformidade em regras de qualidade
- Disponibilidade de 99.9% da plataforma
- Redução de 30% em retrabalho por dados incorretos
- Aumento de 40% no uso de dados para decisões
```

### **Qualitativos**
```yaml
- Adoção da plataforma por todas as áreas de negócio
- Satisfação dos usuários >= 4/5
- Dados como ativo estratégico reconhecido na empresa
- Cultura data-driven estabelecida
- Compliance 100% com LGPD
```

---

## 6.7 Conclusão

Este modelo de administração de dados proposto para o case **"Qualidade do Sinal e Valor dos Planos"** estabelece uma base sólida para:

✅ **Integração eficiente** de múltiplas fontes de dados  
✅ **Qualidade garantida** através de validações automatizadas  
✅ **Governança robusta** com rastreabilidade completa  
✅ **Conformidade** com LGPD e regulamentações  
✅ **Escalabilidade** para crescimento futuro  
✅ **Segurança** em todas as camadas  

A implementação incremental recomendada permite validar hipóteses, ajustar rumos e gerar valor rapidamente, enquanto constrói uma plataforma de dados moderna e sustentável para o longo prazo.

---

**Documento elaborado por:** Equipe de Arquitetura de Dados  
**Data:** Dezembro de 2025  
**Versão:** 1.0
