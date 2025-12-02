"""
Gerador de Dados Sintéticos - Cliente
Case: Qualidade do Sinal e Valor dos Planos

Este script gera dados sintéticos realistas para a entidade Cliente.
"""

import pandas as pd
import numpy as np
from faker import Faker
import random
from datetime import datetime, timedelta
from typing import List
import re

# Configurar Faker para português do Brasil
fake = Faker('pt_BR')
Faker.seed(42)
random.seed(42)


class CPFCNPJGenerator:
    """Gerador de CPF e CNPJ válidos"""
    
    @staticmethod
    def generate_cpf() -> str:
        """Gera um CPF válido"""
        # Gera 9 primeiros dígitos
        cpf = [random.randint(0, 9) for _ in range(9)]
        
        # Calcula primeiro dígito verificador
        sum1 = sum((10 - i) * cpf[i] for i in range(9))
        digit1 = 11 - (sum1 % 11)
        digit1 = 0 if digit1 > 9 else digit1
        cpf.append(digit1)
        
        # Calcula segundo dígito verificador
        sum2 = sum((11 - i) * cpf[i] for i in range(10))
        digit2 = 11 - (sum2 % 11)
        digit2 = 0 if digit2 > 9 else digit2
        cpf.append(digit2)
        
        return ''.join(map(str, cpf))
    
    @staticmethod
    def generate_cnpj() -> str:
        """Gera um CNPJ válido"""
        # Gera 8 primeiros dígitos + 0001
        cnpj = [random.randint(0, 9) for _ in range(8)] + [0, 0, 0, 1]
        
        # Pesos para cálculo
        weights1 = [5, 4, 3, 2, 9, 8, 7, 6, 5, 4, 3, 2]
        weights2 = [6, 5, 4, 3, 2, 9, 8, 7, 6, 5, 4, 3, 2]
        
        # Calcula primeiro dígito verificador
        sum1 = sum(weights1[i] * cnpj[i] for i in range(12))
        digit1 = 11 - (sum1 % 11)
        digit1 = 0 if digit1 > 9 else digit1
        cnpj.append(digit1)
        
        # Calcula segundo dígito verificador
        sum2 = sum(weights2[i] * cnpj[i] for i in range(13))
        digit2 = 11 - (sum2 % 11)
        digit2 = 0 if digit2 > 9 else digit2
        cnpj.append(digit2)
        
        return ''.join(map(str, cnpj))


class SyntheticClienteGenerator:
    """Gerador de dados sintéticos para Cliente"""
    
    def __init__(self):
        self.cpf_cnpj_gen = CPFCNPJGenerator()
        self.generated_cpf_cnpj = set()
    
    def generate(self, n: int = 1000, tipo_pessoa_dist: dict = None) -> pd.DataFrame:
        """
        Gera n registros sintéticos de clientes
        
        Args:
            n: Número de clientes a gerar
            tipo_pessoa_dist: Distribuição de tipos {'PF': 0.8, 'PJ': 0.2}
        
        Returns:
            DataFrame com dados sintéticos
        """
        if tipo_pessoa_dist is None:
            tipo_pessoa_dist = {'PF': 0.85, 'PJ': 0.15}
        
        print(f"Gerando {n} clientes sintéticos...")
        
        data = []
        for i in range(n):
            # Determina tipo de pessoa
            tipo_pessoa = 'PF' if random.random() < tipo_pessoa_dist['PF'] else 'PJ'
            
            # Gera CPF/CNPJ único
            cpf_cnpj = self._generate_unique_cpf_cnpj(tipo_pessoa)
            
            if tipo_pessoa == 'PF':
                cliente = self._generate_pessoa_fisica(i, cpf_cnpj)
            else:
                cliente = self._generate_pessoa_juridica(i, cpf_cnpj)
            
            data.append(cliente)
            
            if (i + 1) % 1000 == 0:
                print(f"  Gerados {i + 1}/{n} clientes...")
        
        print("Geração concluída!")
        return pd.DataFrame(data)
    
    def _generate_unique_cpf_cnpj(self, tipo_pessoa: str) -> str:
        """Gera CPF/CNPJ único"""
        max_attempts = 100
        for _ in range(max_attempts):
            if tipo_pessoa == 'PF':
                doc = self.cpf_cnpj_gen.generate_cpf()
            else:
                doc = self.cpf_cnpj_gen.generate_cnpj()
            
            if doc not in self.generated_cpf_cnpj:
                self.generated_cpf_cnpj.add(doc)
                return doc
        
        raise ValueError("Não foi possível gerar documento único")
    
    def _generate_pessoa_fisica(self, index: int, cpf: str) -> dict:
        """Gera dados de pessoa física"""
        # Gênero
        genero = random.choice(['M', 'F'])
        
        # Nome baseado no gênero
        if genero == 'M':
            nome = fake.name_male()
        else:
            nome = fake.name_female()
        
        # Data de nascimento (18 a 85 anos)
        data_nascimento = fake.date_of_birth(minimum_age=18, maximum_age=85)
        
        # Data de cadastro (últimos 5 anos)
        data_cadastro = fake.date_between(start_date='-5y', end_date='today')
        
        # Segmento baseado em score de crédito
        score_credito = self._generate_score_credito()
        segmento = self._determine_segmento(score_credito)
        
        # Status (maioria ativo)
        status = random.choices(
            ['Ativo', 'Inativo', 'Suspenso'],
            weights=[85, 12, 3]
        )[0]
        
        return {
            'id_cliente': f'CLI{str(index + 1).zfill(10)}',
            'cpf_cnpj': cpf,
            'nome_completo': nome,
            'tipo_pessoa': 'PF',
            'data_nascimento': data_nascimento,
            'genero': genero,
            'email_principal': self._generate_email(nome),
            'telefone_principal': fake.phone_number(),
            'cep': fake.postcode(),
            'endereco_completo': fake.address(),
            'cidade': fake.city(),
            'uf': fake.state_abbr(),
            'segmento': segmento,
            'score_credito': score_credito,
            'classificacao_credito': self._classify_credit(score_credito),
            'data_cadastro': data_cadastro,
            'status': status,
            'origem_dados': 'SYNTHETIC_GENERATOR',
            'data_ultima_atualizacao': datetime.now(),
            'data_carga': datetime.now()
        }
    
    def _generate_pessoa_juridica(self, index: int, cnpj: str) -> dict:
        """Gera dados de pessoa jurídica"""
        # Nome fantasia
        nome = fake.company()
        
        # Data de fundação (últimos 50 anos)
        data_nascimento = fake.date_between(start_date='-50y', end_date='-1y')
        
        # Data de cadastro
        data_cadastro = fake.date_between(start_date='-5y', end_date='today')
        
        # Score de crédito (PJ tende a ter scores diferentes)
        score_credito = self._generate_score_credito_pj()
        segmento = self._determine_segmento_pj(score_credito)
        
        # Status
        status = random.choices(
            ['Ativo', 'Inativo', 'Suspenso'],
            weights=[90, 8, 2]
        )[0]
        
        return {
            'id_cliente': f'CLI{str(index + 1).zfill(10)}',
            'cpf_cnpj': cnpj,
            'nome_completo': nome,
            'tipo_pessoa': 'PJ',
            'data_nascimento': data_nascimento,
            'genero': None,
            'email_principal': self._generate_email_corporativo(nome),
            'telefone_principal': fake.phone_number(),
            'cep': fake.postcode(),
            'endereco_completo': fake.address(),
            'cidade': fake.city(),
            'uf': fake.state_abbr(),
            'segmento': segmento,
            'score_credito': score_credito,
            'classificacao_credito': self._classify_credit(score_credito),
            'data_cadastro': data_cadastro,
            'status': status,
            'origem_dados': 'SYNTHETIC_GENERATOR',
            'data_ultima_atualizacao': datetime.now(),
            'data_carga': datetime.now()
        }
    
    def _generate_score_credito(self) -> int:
        """Gera score de crédito com distribuição realista"""
        # Distribuição: 300-1000, com média em torno de 600-700
        return int(np.random.beta(2, 2) * 700 + 300)
    
    def _generate_score_credito_pj(self) -> int:
        """Gera score de crédito PJ (tende a ser ligeiramente superior)"""
        return int(np.random.beta(2.5, 2) * 700 + 300)
    
    def _determine_segmento(self, score: int) -> str:
        """Determina segmento baseado no score"""
        if score >= 750:
            return 'Premium'
        elif score >= 550:
            return 'Regular'
        else:
            return 'Basic'
    
    def _determine_segmento_pj(self, score: int) -> str:
        """Determina segmento PJ"""
        if score >= 800:
            return 'Empresarial Premium'
        elif score >= 600:
            return 'Empresarial'
        else:
            return 'Empresarial Basic'
    
    def _classify_credit(self, score: int) -> str:
        """Classifica o crédito"""
        if score >= 800:
            return 'Excelente'
        elif score >= 700:
            return 'Bom'
        elif score >= 500:
            return 'Regular'
        else:
            return 'Ruim'
    
    def _generate_email(self, nome: str) -> str:
        """Gera e-mail baseado no nome"""
        # Remove acentos e caracteres especiais
        nome_clean = nome.lower().replace(' ', '.')
        nome_clean = re.sub(r'[áàâã]', 'a', nome_clean)
        nome_clean = re.sub(r'[éèê]', 'e', nome_clean)
        nome_clean = re.sub(r'[íì]', 'i', nome_clean)
        nome_clean = re.sub(r'[óòôõ]', 'o', nome_clean)
        nome_clean = re.sub(r'[úù]', 'u', nome_clean)
        nome_clean = re.sub(r'[ç]', 'c', nome_clean)
        nome_clean = re.sub(r'[^a-z.]', '', nome_clean)
        
        # Domínios populares
        dominios = ['gmail.com', 'hotmail.com', 'outlook.com', 'yahoo.com.br', 'uol.com.br']
        dominio = random.choice(dominios)
        
        return f"{nome_clean}@{dominio}"
    
    def _generate_email_corporativo(self, nome_empresa: str) -> str:
        """Gera e-mail corporativo"""
        # Simplifica nome da empresa
        nome_clean = nome_empresa.lower().replace(' ', '').replace(',', '').replace('.', '')
        nome_clean = re.sub(r'[^a-z]', '', nome_clean)[:15]
        
        return f"contato@{nome_clean}.com.br"


def main():
    """Função principal para geração de dados"""
    # Configurações
    N_CLIENTES = 10000  # Ajuste conforme necessário
    OUTPUT_FILE = 'dados_sinteticos_cliente.csv'
    
    # Gerador
    generator = SyntheticClienteGenerator()
    
    # Gerar dados
    df_clientes = generator.generate(n=N_CLIENTES)
    
    # Estatísticas
    print("\n=== Estatísticas dos Dados Gerados ===")
    print(f"Total de clientes: {len(df_clientes)}")
    print(f"\nDistribuição por tipo de pessoa:")
    print(df_clientes['tipo_pessoa'].value_counts())
    print(f"\nDistribuição por segmento:")
    print(df_clientes['segmento'].value_counts())
    print(f"\nDistribuição por status:")
    print(df_clientes['status'].value_counts())
    print(f"\nScore de crédito - Estatísticas:")
    print(df_clientes['score_credito'].describe())
    
    # Salvar
    df_clientes.to_csv(OUTPUT_FILE, index=False, encoding='utf-8-sig')
    print(f"\n✓ Dados salvos em: {OUTPUT_FILE}")
    
    # Validação básica
    print("\n=== Validações Básicas ===")
    print(f"✓ CPF/CNPJ únicos: {df_clientes['cpf_cnpj'].nunique() == len(df_clientes)}")
    print(f"✓ Sem valores nulos em campos obrigatórios: {df_clientes[['cpf_cnpj', 'nome_completo', 'tipo_pessoa']].notna().all().all()}")
    print(f"✓ Score entre 300-1000: {(df_clientes['score_credito'] >= 300).all() and (df_clientes['score_credito'] <= 1000).all()}")


if __name__ == "__main__":
    main()
