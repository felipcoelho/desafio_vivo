# 5. Estratégia de Dados para Testes
## Case: Qualidade do Sinal e Valor dos Planos

---

## 5.1 Visão Geral

A estratégia de dados para testes tem como objetivo fornecer **dados realistas e seguros** para ambientes de desenvolvimento e homologação, garantindo:

1. **Privacidade**: Proteção de dados sensíveis (LGPD)
2. **Realismo**: Dados que representam cenários reais
3. **Cobertura**: Diversidade de casos de teste
4. **Consistência**: Integridade referencial mantida
5. **Repetibilidade**: Testes reproduzíveis

---

## 5.2 Abordagens de Geração de Dados

### **Comparação de Abordagens**

| Abordagem | Vantagens | Desvantagens | Uso Recomendado |
|-----------|-----------|--------------|-----------------|
| **Dados Sintéticos** | 100% seguro, escalável | Pode não capturar complexidade real | Desenvolvimento inicial, testes unitários |
| **Mascaramento** | Mantém padrões reais | Requer acesso a dados produtivos | Testes de integração, homologação |
| **Subsetting** | Dados reais reduzidos | Ainda contém dados sensíveis | Análises exploratórias (com mascaramento) |
| **Anonimização** | Irreversível, mais seguro | Perde alguns relacionamentos | Pesquisa, análises estatísticas |

---

## 5.3 Estratégia por Camada

### **Bronze Layer (Raw Data)**
```yaml
Abordagem: Dados Sintéticos Completos
Justificativa: Camada mais próxima da origem, não necessita de dados reais
Técnica: Geração via Faker + regras de negócio customizadas
Volume: 10% do volume de produção (mínimo 100k registros)
Refresh: Semanal
```

### **Silver Layer (Curated Data)**
```yaml
Abordagem: Mascaramento + Dados Sintéticos
Justificativa: Necessita de padrões reais para testar transformações
Técnica: Mascaramento de PII + geração sintética para gaps
Volume: 10% do volume de produção
Refresh: Semanal
```

### **Gold Layer (Business Data)**
```yaml
Abordagem: Mascaramento + Subsetting
Justificativa: Necessita de métricas realistas para testes de BI
Técnica: Mascaramento completo de PII + subsetting estratificado
Volume: 5% do volume de produção
Refresh: Mensal
```

---

## 5.4 Técnicas de Mascaramento

### **Mascaramento de CPF/CNPJ**

#### **Técnica 1: Substituição por Valores Válidos Fictícios**
```python
def mask_cpf(cpf: str) -> str:
    """Substitui CPF por valor válido mas fictício"""
    # Mantém padrão, mas gera novo CPF válido
    return generate_valid_cpf()
```

**Exemplo:**
- Original: `123.456.789-00`
- Mascarado: `987.654.321-09`

#### **Técnica 2: Mascaramento Parcial**
```python
def partial_mask_cpf(cpf: str) -> str:
    """Mascara parcialmente o CPF"""
    # Mostra primeiros 3 e últimos 2 dígitos
    return f"{cpf[:3]}.***.***.{cpf[-2:]}"
```

**Exemplo:**
- Original: `123.456.789-00`
- Mascarado: `123.***.***-00`

---

### **Mascaramento de Nome**

#### **Técnica: Substituição por Nomes Fictícios**
```python
def mask_nome(nome: str) -> str:
    """Substitui nome por fictício mantendo características"""
    # Mantém gênero, número de palavras
    genero = detectar_genero(nome)
    qtd_palavras = len(nome.split())
    return faker.name(genero=genero, palavras=qtd_palavras)
```

**Exemplo:**
- Original: `João da Silva Santos`
- Mascarado: `Carlos de Oliveira Lima`

---

### **Mascaramento de E-mail**

#### **Técnica: Domínio Fictício com Padrão Preservado**
```python
def mask_email(email: str) -> str:
    """Mascara e-mail mantendo padrão"""
    local, domain = email.split('@')
    masked_local = f"user{hash(local) % 100000}"
    return f"{masked_local}@example-test.com"
```

**Exemplo:**
- Original: `joao.silva@gmail.com`
- Mascarado: `user12345@example-test.com`

---

### **Mascaramento de Telefone**

#### **Técnica: Número Fictício no Mesmo DDD**
```python
def mask_telefone(telefone: str) -> str:
    """Mascara telefone mantendo DDD"""
    ddd = telefone[:2]
    numero_ficticio = f"{random.randint(90000, 99999)}{random.randint(1000, 9999)}"
    return f"{ddd}{numero_ficticio}"
```

**Exemplo:**
- Original: `(11) 98765-4321`
- Mascarado: `(11) 91234-5678`

---

### **Mascaramento de Dados Financeiros**

#### **Técnica: Variação Percentual Aleatória**
```python
def mask_valor_financeiro(valor: float) -> float:
    """Aplica variação aleatória mantendo ordem de grandeza"""
    # Variação de ±20%
    variacao = random.uniform(0.8, 1.2)
    return round(valor * variacao, 2)
```

**Exemplo:**
- Original: `R$ 150,00`
- Mascarado: `R$ 167,45`

---

## 5.5 Geração de Dados Sintéticos

### **Estrutura de Geração**

```python
from faker import Faker
import random
from datetime import datetime, timedelta

fake = Faker('pt_BR')

class SyntheticDataGenerator:
    """Gerador de dados sintéticos"""
    
    def generate_cliente(self, n: int = 1000) -> pd.DataFrame:
        """Gera registros sintéticos de clientes"""
        data = []
        
        for i in range(n):
            tipo_pessoa = random.choice(['PF', 'PJ'])
            
            if tipo_pessoa == 'PF':
                cpf_cnpj = self._generate_cpf()
                nome = fake.name()
                data_nascimento = fake.date_of_birth(minimum_age=18, maximum_age=80)
            else:
                cpf_cnpj = self._generate_cnpj()
                nome = fake.company()
                data_nascimento = fake.date_between(start_date='-50y', end_date='-1y')
            
            cliente = {
                'id_cliente': f'CLI{str(i+1).zfill(8)}',
                'cpf_cnpj': cpf_cnpj,
                'nome_completo': nome,
                'tipo_pessoa': tipo_pessoa,
                'data_nascimento': data_nascimento,
                'genero': random.choice(['M', 'F']) if tipo_pessoa == 'PF' else None,
                'email_principal': fake.email(),
                'telefone_principal': fake.phone_number(),
                'cidade': fake.city(),
                'uf': fake.state_abbr(),
                'segmento': random.choice(['Premium', 'Regular', 'Basic']),
                'score_credito': random.randint(300, 900),
                'status': random.choice(['Ativo'] * 85 + ['Inativo'] * 10 + ['Suspenso'] * 5),
                'data_cadastro': fake.date_between(start_date='-5y', end_date='today')
            }
            
            data.append(cliente)
        
        return pd.DataFrame(data)
    
    def generate_evento_rede(self, clientes: List[str], n: int = 10000) -> pd.DataFrame:
        """Gera eventos de rede sintéticos"""
        data = []
        
        for i in range(n):
            tecnologia = random.choice(['4G'] * 70 + ['5G'] * 20 + ['3G'] * 10)
            
            # Sinal realista baseado na tecnologia
            if tecnologia == '5G':
                sinal_dbm = random.uniform(-80, -60)
                velocidade_down = random.uniform(50, 500)
            elif tecnologia == '4G':
                sinal_dbm = random.uniform(-95, -70)
                velocidade_down = random.uniform(10, 150)
            else:  # 3G
                sinal_dbm = random.uniform(-110, -85)
                velocidade_down = random.uniform(1, 20)
            
            evento = {
                'id_evento': f'EVT{str(i+1).zfill(12)}',
                'id_cliente': random.choice(clientes),
                'timestamp_evento': fake.date_time_between(start_date='-30d', end_date='now'),
                'tecnologia': tecnologia,
                'intensidade_sinal_dbm': round(sinal_dbm, 2),
                'velocidade_download_mbps': round(velocidade_down, 2),
                'velocidade_upload_mbps': round(velocidade_down * 0.4, 2),
                'latitude': float(fake.latitude()),
                'longitude': float(fake.longitude()),
                'status_chamada': random.choice(['Sucesso'] * 95 + ['Queda'] * 3 + ['Falha'] * 2)
            }
            
            data.append(evento)
        
        return pd.DataFrame(data)
```

---

## 5.6 Estratégia de Subsetting

### **Subsetting Estratificado**

```yaml
Objetivo: Manter representatividade estatística com volume reduzido

Estratificação por:
  - Segmento de cliente (Premium, Regular, Basic)
  - Região geográfica (Norte, Sul, Leste, Oeste, Centro)
  - Tipo de plano (Pós-pago, Pré-pago, Controle)
  - Faixa de receita

Proporções:
  - Manter distribuição proporcional dos estratos
  - Garantir mínimo de 100 registros por estrato
  - Sobreamostrar casos raros/edge cases (+ 20%)

Técnica SQL:
  SELECT *
  FROM (
    SELECT *,
           ROW_NUMBER() OVER (
             PARTITION BY segmento, regiao, tipo_plano 
             ORDER BY RANDOM()
           ) as rn
    FROM tabela_origem
  ) t
  WHERE rn <= [n_por_estrato]
```

---

## 5.7 Matriz de Dados para Testes

### **Ambiente de Desenvolvimento**

| Entidade | Abordagem | Volume | Refresh | PII Mascarado |
|----------|-----------|--------|---------|---------------|
| Cliente | Sintético 100% | 10k | Semanal | N/A |
| Plano | Cópia de Produção | 100% | Mensal | Não |
| Contrato | Sintético + Mascaramento | 20k | Semanal | Sim |
| Evento Rede | Sintético 100% | 100k | Semanal | N/A |
| Célula | Cópia de Produção | 100% | Mensal | Não |

### **Ambiente de Homologação**

| Entidade | Abordagem | Volume | Refresh | PII Mascarado |
|----------|-----------|--------|---------|---------------|
| Cliente | Mascaramento | 50k | Quinzenal | Sim |
| Plano | Cópia de Produção | 100% | Mensal | Não |
| Contrato | Mascaramento + Subsetting | 100k | Quinzenal | Sim |
| Evento Rede | Mascaramento + Subsetting | 500k | Quinzenal | Sim |
| Célula | Cópia de Produção | 100% | Mensal | Não |

---

## 5.8 Cenários de Teste Cobertos

### **Cenários Funcionais**

1. **Cliente com múltiplos contratos**
   - 10% dos clientes têm 2+ linhas
   
2. **Contratos com diferentes status**
   - Ativo: 80%, Cancelado: 15%, Suspenso: 5%
   
3. **Eventos de rede com variação de qualidade**
   - Excelente: 40%, Bom: 35%, Regular: 20%, Ruim: 5%
   
4. **Clientes inadimplentes**
   - 5% dos contratos com atraso > 30 dias
   
5. **Planos descontinuados ainda em uso**
   - 3% dos contratos com planos descontinuados

### **Cenários de Borda (Edge Cases)**

1. **CPF/CNPJ inválidos** (para testes de validação)
2. **Valores nulos em campos não obrigatórios**
3. **Datas futuras** (para testes de rejeição)
4. **Valores fora do range** (velocidades impossíveis)
5. **Duplicatas de chaves** (para testes de unicidade)

---

## 5.9 Processo de Atualização de Dados

### **Workflow de Refresh**

```
┌──────────────────────┐
│ Agendar Refresh      │ ← Cron job semanal/mensal
└──────────┬───────────┘
           │
           ▼
┌──────────────────────┐
│ Extrair Produção     │ ← Subsetting estratificado
└──────────┬───────────┘
           │
           ▼
┌──────────────────────┐
│ Aplicar Mascaramento │ ← Mascara PII/Sensível
└──────────┬───────────┘
           │
           ▼
┌──────────────────────┐
│ Gerar Sintéticos     │ ← Complementa com dados sintéticos
└──────────┬───────────┘
           │
           ▼
┌──────────────────────┐
│ Validar Qualidade    │ ← Executa regras de qualidade
└──────────┬───────────┘
           │
           ▼
┌──────────────────────┐
│ Carregar em Teste    │ ← Truncate + Load
└──────────┬───────────┘
           │
           ▼
┌──────────────────────┐
│ Notificar Equipe     │ ← E-mail com sumário
└──────────────────────┘
```

---

## 5.10 Ferramentas Recomendadas

### **Mascaramento de Dados**

| Ferramenta | Tipo | Vantagens |
|------------|------|-----------|
| **Delphix** | Enterprise | Mascaramento avançado, subsetting, provisionamento rápido |
| **IBM InfoSphere Optim** | Enterprise | Integração com DB2, Oracle, SQL Server |
| **Tonic.ai** | Cloud | Especializado em dados sintéticos realistas |
| **Python Faker** | Open Source | Flexível, customizável, sem custo |
| **PostgreSQL Anonymizer** | Open Source | Extensão nativa PostgreSQL |

### **Geração de Dados Sintéticos**

| Ferramenta | Descrição |
|------------|-----------|
| **Faker (Python)** | Geração de dados fake em múltiplos idiomas |
| **Mockaroo** | Plataforma web para geração de dados sintéticos |
| **Gretel.ai** | IA para geração de dados sintéticos ultra-realistas |
| **Synthetic Data Vault (SDV)** | Framework Python para dados sintéticos com ML |

---

## 5.11 Conformidade LGPD

### **Checklist de Conformidade**

- [ ] Dados pessoais sensíveis são mascarados/anonimizados
- [ ] Não há possibilidade de re-identificação
- [ ] Acesso a dados de teste é controlado e auditado
- [ ] Documentação de finalidade dos dados de teste
- [ ] Termo de responsabilidade assinado por usuários
- [ ] Logs de acesso são mantidos por período definido
- [ ] Dados de teste não são exportados para fora da empresa
- [ ] Processo de descarte seguro após fim do uso

---

## 5.12 Scripts de Implementação

Ver scripts em:
- `scripts/synthetic_data/generate_cliente_data.py`
- `scripts/synthetic_data/generate_evento_rede_data.py`
- `scripts/data_masking/mask_pii_data.py`

---

## 5.13 Métricas de Sucesso

| Métrica | Meta | Medição |
|---------|------|---------|
| **Cobertura de Cenários** | 100% | % de casos de uso cobertos |
| **Tempo de Provisionamento** | < 4h | Tempo para refresh completo |
| **Qualidade dos Dados de Teste** | 95% | % de conformidade com regras de qualidade |
| **Incidentes de Privacidade** | 0 | Número de exposições de dados reais |
| **Satisfação dos Testadores** | >= 4/5 | Pesquisa trimestral |

---

**Próximo**: [6. Premissas e Recomendações](../06_premissas_recomendacoes/)
