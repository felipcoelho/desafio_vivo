# 2. Catálogo de Dados com Glossário
## Case: Qualidade do Sinal e Valor dos Planos

---

## 2.1 Visão Geral

O Catálogo de Dados é a base da governança de dados, fornecendo uma visão centralizada e organizada de todos os ativos de dados da organização. Este documento estrutura os **domínios de dados**, **entidades**, **atributos** e o **glossário de termos de negócio**.

---

## 2.2 Estrutura de Domínios de Dados

### **Hierarquia de Domínios**

```
EMPRESA
├── DOMÍNIO: CLIENTE
│   ├── Subdomínio: Cadastro
│   ├── Subdomínio: Relacionamento
│   └── Subdomínio: Segmentação
│
├── DOMÍNIO: PRODUTO
│   ├── Subdomínio: Planos
│   ├── Subdomínio: Serviços
│   └── Subdomínio: Ofertas
│
├── DOMÍNIO: REDE E INFRAESTRUTURA
│   ├── Subdomínio: Qualidade de Sinal
│   ├── Subdomínio: Cobertura
│   └── Subdomínio: Topologia de Rede
│
├── DOMÍNIO: FINANCEIRO
│   ├── Subdomínio: Faturamento
│   ├── Subdomínio: Cobranças
│   └── Subdomínio: Receitas
│
└── DOMÍNIO: EXPERIÊNCIA DO CLIENTE
    ├── Subdomínio: Satisfação
    ├── Subdomínio: Reclamações
    └── Subdomínio: Atendimento
```

---

## 2.3 Catálogo de Entidades por Domínio

### **DOMÍNIO: CLIENTE**

#### **Entidade: CLIENTE**
**Descrição**: Representa pessoas físicas ou jurídicas que possuem relacionamento comercial com a empresa.

| Atributo | Nome Negócio | Tipo | Descrição | Classificação | Obrigatório |
|----------|--------------|------|-----------|---------------|-------------|
| `id_cliente` | Identificador do Cliente | Identificador | Código único do cliente no sistema | Identificador | Sim |
| `cpf_cnpj` | CPF/CNPJ | Dado Pessoal Sensível | Documento de identificação | PII - Sensível | Sim |
| `nome_completo` | Nome Completo | Dado Pessoal | Nome completo do cliente | PII | Sim |
| `data_nascimento` | Data de Nascimento | Dado Pessoal | Data de nascimento (PF) ou fundação (PJ) | PII | Sim |
| `email_principal` | E-mail Principal | Dado Pessoal | E-mail de contato principal | PII | Sim |
| `telefone_principal` | Telefone Principal | Dado Pessoal | Telefone de contato | PII | Sim |
| `segmento` | Segmento do Cliente | Classificação | Segmento comercial (Premium/Regular/Basic) | Público | Sim |
| `score_credito` | Score de Crédito | Métrica | Score de análise de crédito (0-1000) | Confidencial | Não |
| `status` | Status do Cliente | Status | Situação atual do cliente | Público | Sim |

**Proprietário de Dados**: Diretoria de Cliente  
**Steward de Dados**: Gerente de Cadastro de Clientes  
**Frequência de Atualização**: Tempo real / Diário  
**Retenção**: 5 anos após encerramento do relacionamento  

---

#### **Entidade: CONTRATO**
**Descrição**: Representa o vínculo contratual entre cliente e a empresa para um plano específico.

| Atributo | Nome Negócio | Tipo | Descrição | Classificação | Obrigatório |
|----------|--------------|------|-----------|---------------|-------------|
| `id_contrato` | Número do Contrato | Identificador | Código único do contrato | Identificador | Sim |
| `id_cliente` | Cliente | Relacionamento | Cliente titular do contrato | Identificador | Sim |
| `id_plano` | Plano Contratado | Relacionamento | Plano comercial contratado | Identificador | Sim |
| `data_ativacao` | Data de Ativação | Data | Data de início do contrato | Público | Sim |
| `valor_plano` | Valor do Plano | Monetário | Valor mensal do plano | Confidencial | Sim |
| `status_contrato` | Status do Contrato | Status | Situação atual do contrato | Público | Sim |
| `status_pagamento` | Status de Pagamento | Status | Situação de pagamento | Confidencial | Sim |
| `dias_atraso` | Dias em Atraso | Métrica | Quantidade de dias de atraso | Confidencial | Não |

**Proprietário de Dados**: Diretoria Financeira  
**Steward de Dados**: Gerente de Contratos  
**Frequência de Atualização**: Diário  
**Retenção**: 7 anos (requisito fiscal)  

---

### **DOMÍNIO: PRODUTO**

#### **Entidade: PLANO**
**Descrição**: Representa os planos comerciais oferecidos aos clientes.

| Atributo | Nome Negócio | Tipo | Descrição | Classificação | Obrigatório |
|----------|--------------|------|-----------|---------------|-------------|
| `id_plano` | Código do Plano | Identificador | Código único do plano | Identificador | Sim |
| `nome_plano` | Nome Comercial | Texto | Nome comercial do plano | Público | Sim |
| `tipo_plano` | Tipo de Plano | Classificação | Pós-pago, Pré-pago ou Controle | Público | Sim |
| `categoria_plano` | Categoria | Classificação | Individual, Família ou Empresarial | Público | Sim |
| `franquia_dados_gb` | Franquia de Dados (GB) | Métrica | Quantidade de dados inclusos em GB | Público | Sim |
| `valor_plano` | Valor Mensal | Monetário | Preço mensal do plano | Público | Sim |
| `tecnologia_principal` | Tecnologia | Classificação | Tecnologia principal (3G/4G/5G) | Público | Sim |
| `status_plano` | Status do Plano | Status | Ativo ou Descontinuado | Público | Sim |

**Proprietário de Dados**: Diretoria de Produtos  
**Steward de Dados**: Gerente de Produtos Móveis  
**Frequência de Atualização**: Sob demanda  
**Retenção**: Indefinido (dados históricos)  

---

### **DOMÍNIO: REDE E INFRAESTRUTURA**

#### **Entidade: EVENTO_REDE**
**Descrição**: Registros de eventos de uso da rede móvel pelos clientes.

| Atributo | Nome Negócio | Tipo | Descrição | Classificação | Obrigatório |
|----------|--------------|------|-----------|---------------|-------------|
| `id_evento` | Identificador do Evento | Identificador | Código único do evento | Identificador | Sim |
| `id_cliente` | Cliente | Relacionamento | Cliente que gerou o evento | Identificador | Sim |
| `timestamp_evento` | Data/Hora do Evento | Timestamp | Momento exato do evento | Público | Sim |
| `tipo_evento` | Tipo de Evento | Classificação | Categoria do evento (Voz/Dados/SMS) | Público | Sim |
| `tecnologia` | Tecnologia Utilizada | Classificação | 3G, 4G ou 5G | Público | Sim |
| `intensidade_sinal_dbm` | Intensidade do Sinal (dBm) | Métrica | Força do sinal em decibel-miliwatt | Técnico | Sim |
| `qualidade_sinal` | Qualidade do Sinal | Classificação | Excelente/Bom/Regular/Ruim | Técnico | Sim |
| `velocidade_download_mbps` | Velocidade Download (Mbps) | Métrica | Velocidade de download medida | Técnico | Não |
| `status_chamada` | Status da Chamada | Status | Sucesso, Queda ou Falha | Técnico | Não |

**Proprietário de Dados**: Diretoria de Tecnologia e Rede  
**Steward de Dados**: Gerente de Operações de Rede  
**Frequência de Atualização**: Tempo real  
**Retenção**: 12 meses (hot), 36 meses (cold)  

---

#### **Entidade: CELULA_REDE**
**Descrição**: Representa as células (antenas) da rede móvel.

| Atributo | Nome Negócio | Tipo | Descrição | Classificação | Obrigatório |
|----------|--------------|------|-----------|---------------|-------------|
| `id_celula` | Código da Célula | Identificador | Código único da célula | Identificador | Sim |
| `nome_celula` | Nome da Célula | Texto | Nome identificador da célula | Técnico | Sim |
| `tecnologia` | Tecnologia | Classificação | 3G, 4G ou 5G | Técnico | Sim |
| `latitude` | Latitude | Coordenada | Coordenada geográfica | Técnico | Sim |
| `longitude` | Longitude | Coordenada | Coordenada geográfica | Técnico | Sim |
| `cidade` | Cidade | Localização | Cidade onde está localizada | Público | Sim |
| `uf` | Estado | Localização | Unidade Federativa | Público | Sim |
| `capacidade_usuarios` | Capacidade de Usuários | Métrica | Capacidade simultânea de usuários | Técnico | Sim |
| `status_celula` | Status da Célula | Status | Ativa, Manutenção ou Inativa | Técnico | Sim |

**Proprietário de Dados**: Diretoria de Tecnologia e Rede  
**Steward de Dados**: Gerente de Infraestrutura de Rede  
**Frequência de Atualização**: Diário  
**Retenção**: Indefinido  

---

### **DOMÍNIO: FINANCEIRO**

#### **Entidade: FATURAMENTO**
**Descrição**: Registros de faturamento mensal dos contratos.

| Atributo | Nome Negócio | Tipo | Descrição | Classificação | Obrigatório |
|----------|--------------|------|-----------|---------------|-------------|
| `id_fatura` | Número da Fatura | Identificador | Código único da fatura | Identificador | Sim |
| `id_contrato` | Contrato | Relacionamento | Contrato relacionado | Identificador | Sim |
| `data_vencimento` | Data de Vencimento | Data | Data de vencimento da fatura | Confidencial | Sim |
| `valor_total` | Valor Total | Monetário | Valor total da fatura | Confidencial | Sim |
| `valor_plano` | Valor do Plano | Monetário | Valor do plano base | Confidencial | Sim |
| `valor_excedente` | Valor de Excedente | Monetário | Cobranças por uso excedente | Confidencial | Não |
| `receita_gerada` | Receita Gerada | Monetário | Receita efetivamente gerada | Confidencial | Sim |

**Proprietário de Dados**: Diretoria Financeira  
**Steward de Dados**: Gerente de Faturamento  
**Frequência de Atualização**: Mensal  
**Retenção**: 7 anos (requisito fiscal)  

---

### **DOMÍNIO: EXPERIÊNCIA DO CLIENTE**

#### **Entidade: RECLAMACAO**
**Descrição**: Registros de reclamações e solicitações de clientes.

| Atributo | Nome Negócio | Tipo | Descrição | Classificação | Obrigatório |
|----------|--------------|------|-----------|---------------|-------------|
| `id_reclamacao` | Número da Reclamação | Identificador | Código único da reclamação | Identificador | Sim |
| `id_cliente` | Cliente | Relacionamento | Cliente que registrou a reclamação | Identificador | Sim |
| `data_abertura` | Data de Abertura | Timestamp | Data/hora da abertura | Público | Sim |
| `tipo_reclamacao` | Tipo de Reclamação | Classificação | Tipo da reclamação | Público | Sim |
| `categoria` | Categoria | Classificação | Categoria (Qualidade/Faturamento/etc) | Público | Sim |
| `status` | Status | Status | Aberta, Em Análise, Resolvida, Fechada | Público | Sim |
| `avaliacao_resolucao` | Avaliação | Métrica | Avaliação da resolução (1-5) | Público | Não |

**Proprietário de Dados**: Diretoria de Experiência do Cliente  
**Steward de Dados**: Gerente de Atendimento  
**Frequência de Atualização**: Tempo real  
**Retenção**: 5 anos  

---

## 2.4 Glossário de Termos de Negócio

### **A**

**Ativação**: Processo de início de vigência de um contrato ou serviço para um cliente.

**Atendimento**: Interação entre a empresa e o cliente através de diversos canais (telefone, chat, loja física, aplicativo).

### **B**

**Base Única de Clientes**: Sistema centralizado que consolida informações de clientes de múltiplas fontes.

### **C**

**Call Drop (Chamada Caída)**: Chamada de voz que é interrompida involuntariamente antes do término natural.

**Capacidade da Célula**: Número máximo de usuários que uma célula de rede pode atender simultaneamente.

**Categoria de Plano**: Classificação de planos em Individual, Família ou Empresarial conforme o público-alvo.

**Célula de Rede**: Unidade básica de cobertura da rede móvel, geralmente associada a uma antena ou conjunto de antenas.

**Churn**: Taxa de cancelamento ou perda de clientes em um determinado período.

**Churn Risk Score**: Pontuação que indica a probabilidade de um cliente cancelar o contrato (0-100).

**Classificação de Crédito**: Categoria de risco de crédito de um cliente (Ex: Excelente, Bom, Regular, Ruim).

**Cobertura**: Área geográfica onde há disponibilidade de sinal da rede móvel.

**Cobertura 4G/5G**: Percentual de tempo ou área onde o cliente possui acesso às tecnologias 4G ou 5G.

**Consumo de Dados**: Volume de dados (em GB) efetivamente utilizado pelo cliente em um período.

### **D**

**dBm (Decibel-miliwatt)**: Unidade de medida da intensidade do sinal de rede móvel. Valores típicos: -50 dBm (excelente) a -120 dBm (sem sinal).

**Densidade Populacional**: Classificação de uma região quanto à concentração de habitantes (Alta, Média, Baixa).

**Dia de Vencimento**: Dia do mês em que a fatura do cliente vence.

**Dias em Atraso**: Quantidade de dias entre a data de vencimento de uma fatura e a data atual sem pagamento.

### **E**

**Evento de Rede**: Qualquer interação ou transação do cliente com a rede móvel (chamada, uso de dados, SMS).

**Excedente**: Valor cobrado pelo uso de serviços além da franquia contratada.

### **F**

**Faturamento**: Processo de geração de cobranças mensais referentes aos serviços prestados.

**Franquia de Dados**: Quantidade de dados (em GB) incluída no plano sem cobrança adicional.

**Franquia de Voz**: Quantidade de minutos de chamadas incluídos no plano sem cobrança adicional.

### **G**

**Geração de Receita**: Valor monetário efetivamente recebido pela empresa de um cliente.

### **I**

**Inadimplência**: Situação de não pagamento de faturas no prazo estabelecido.

**Intensidade do Sinal**: Medida da força do sinal da rede móvel recebido pelo dispositivo do cliente.

### **L**

**Latência**: Tempo de resposta da rede, medido em milissegundos (ms). Menor latência = melhor experiência.

**Localidade**: Região geográfica definida por critérios como cidade, bairro, CEP ou célula de rede.

### **M**

**Mascaramento de Dados**: Técnica de proteção de dados sensíveis substituindo valores reais por fictícios.

**Metadados**: Dados sobre dados, incluindo informações técnicas e de negócio sobre os ativos de dados.

**Metadados de Negócio**: Informações sobre significado, proprietário, regras de negócio e contexto dos dados.

**Metadados Técnicos**: Informações sobre estrutura, tipo, tamanho, formato e localização física dos dados.

### **N**

**NPS (Net Promoter Score)**: Métrica de satisfação e lealdade do cliente, variando de -100 a +100.

### **P**

**Percentual de Uso da Franquia**: Proporção da franquia de dados que foi consumida pelo cliente (%).

**PII (Personally Identifiable Information)**: Informação pessoal identificável que requer proteção especial.

**Plano Controle**: Tipo de plano com valor fixo mensal e franquia definida de dados e voz.

**Plano Pós-pago**: Plano onde o cliente paga após o uso dos serviços no mês.

**Plano Pré-pago**: Plano onde o cliente paga antecipadamente por créditos de uso.

**Proprietário de Dados**: Executivo responsável por um domínio de dados e suas regras de negócio.

### **Q**

**Qualidade de Dados**: Medida de quão adequados os dados são para seu propósito pretendido.

**Qualidade do Sinal**: Classificação qualitativa da intensidade do sinal (Excelente, Bom, Regular, Ruim).

### **R**

**Reclamação**: Manifestação formal de insatisfação do cliente registrada em algum canal de atendimento.

**Receita Gerada**: Valor monetário efetivamente recebido de um cliente em um período.

**Regra de Qualidade**: Definição formal de um critério que os dados devem atender.

**Retenção de Dados**: Período pelo qual os dados devem ser mantidos antes de serem descartados.

**Roaming**: Serviço que permite uso da rede móvel fora da área de cobertura original.

### **S**

**Score de Crédito**: Pontuação numérica (0-1000) que representa a capacidade de pagamento do cliente.

**Segmento de Cliente**: Classificação de clientes em grupos (Premium, Regular, Basic) para estratégias diferenciadas.

**SLA (Service Level Agreement)**: Acordo de nível de serviço com métricas de qualidade esperadas.

**Steward de Dados**: Profissional responsável pela gestão operacional e qualidade de um conjunto de dados.

**Status de Pagamento**: Situação atual do pagamento de uma fatura (Pago, Pendente, Atrasado).

### **T**

**Taxa de Sucesso de Chamadas**: Percentual de chamadas completadas com sucesso em relação ao total de tentativas.

**Tecnologia de Rede**: Geração da tecnologia móvel (3G, 4G, 5G).

**Tipo de Plano**: Classificação básica de planos (Pós-pago, Pré-pago, Controle).

**Tráfego de Rede**: Volume total de dados transmitidos através da rede.

### **V**

**Velocidade de Download**: Taxa de transferência de dados da rede para o dispositivo (Mbps).

**Velocidade de Upload**: Taxa de transferência de dados do dispositivo para a rede (Mbps).

**Versionamento**: Controle de versões de dados ou estruturas ao longo do tempo.

**VIP**: Classificação de cliente com nível diferenciado de atendimento e benefícios.

---

## 2.5 Classificação de Dados

### **Níveis de Classificação**

| Classificação | Descrição | Exemplos | Controles |
|---------------|-----------|----------|-----------|
| **Público** | Dados sem restrição de acesso | Nomes de planos, tecnologias | Nenhum controle especial |
| **Interno** | Dados para uso interno da empresa | Métricas operacionais, relatórios | Acesso apenas colaboradores |
| **Confidencial** | Dados sensíveis ao negócio | Valores financeiros, estratégias | Acesso restrito e auditado |
| **PII** | Dados pessoais identificáveis | Nome, e-mail, telefone | Conformidade LGPD |
| **PII Sensível** | Dados pessoais altamente sensíveis | CPF/CNPJ, score de crédito | Conformidade LGPD + Criptografia |
| **Técnico** | Dados de natureza técnica | Logs, métricas de rede | Acesso equipes técnicas |

---

## 2.6 Matriz de Responsabilidades

| Domínio | Proprietário | Steward | Consumidores Principais |
|---------|--------------|---------|------------------------|
| Cliente | Diretoria de Cliente | Gerente de Cadastro | Marketing, Vendas, Atendimento |
| Produto | Diretoria de Produtos | Gerente de Produtos Móveis | Vendas, Marketing, Financeiro |
| Rede | Diretoria de Tecnologia | Gerente de Operações de Rede | Engenharia, Operações |
| Financeiro | Diretoria Financeira | Gerente de Faturamento | Contabilidade, Cobrança |
| Experiência | Diretoria de Experiência | Gerente de Atendimento | Atendimento, Qualidade |

---

## 2.7 Políticas de Retenção

| Tipo de Dado | Período Hot (Acesso Rápido) | Período Warm (Arquivamento) | Período de Descarte |
|--------------|----------------------------|----------------------------|---------------------|
| Eventos de Rede | 12 meses | 36 meses | 60 meses |
| Contratos e Faturamento | 24 meses | 84 meses | Nunca (requisito fiscal) |
| Dados Cadastrais | Enquanto ativo | 5 anos após inativação | 7 anos após inativação |
| Reclamações | 24 meses | 60 meses | 60 meses |
| Logs Técnicos | 3 meses | 12 meses | 24 meses |

---

**Próximo**: [3. Metadados Técnicos e de Negócio](../03_metadados/)
