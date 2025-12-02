"""
Framework de Qualidade de Dados
Case: Qualidade do Sinal e Valor dos Planos

Este módulo fornece funcionalidades para validação de qualidade de dados.
"""

import pandas as pd
import numpy as np
from typing import Dict, List, Tuple, Optional
from datetime import datetime
import logging
import re

# Configurar logging
logging.basicConfig(
    level=logging.INFO,
    format='%(asctime)s - %(name)s - %(levelname)s - %(message)s'
)
logger = logging.getLogger(__name__)


class DataQualityValidator:
    """Classe base para validação de qualidade de dados"""
    
    def __init__(self, entity_name: str):
        self.entity_name = entity_name
        self.validation_results = []
        
    def add_validation_result(self, rule_name: str, result: Dict):
        """Adiciona resultado de validação"""
        result['entity'] = self.entity_name
        result['rule_name'] = rule_name
        result['timestamp'] = datetime.now()
        self.validation_results.append(result)
        
    def get_results_summary(self) -> pd.DataFrame:
        """Retorna resumo dos resultados de validação"""
        if not self.validation_results:
            return pd.DataFrame()
        return pd.DataFrame(self.validation_results)
    
    @staticmethod
    def validate_not_null(df: pd.DataFrame, columns: List[str]) -> Tuple[bool, int, List]:
        """Valida se colunas não contêm valores nulos"""
        invalid_rows = df[df[columns].isnull().any(axis=1)]
        is_valid = len(invalid_rows) == 0
        count_invalid = len(invalid_rows)
        invalid_ids = invalid_rows.index.tolist() if not is_valid else []
        return is_valid, count_invalid, invalid_ids
    
    @staticmethod
    def validate_range(df: pd.DataFrame, column: str, min_val: float, max_val: float) -> Tuple[bool, int, List]:
        """Valida se valores estão dentro de um range"""
        invalid_rows = df[(df[column] < min_val) | (df[column] > max_val)]
        is_valid = len(invalid_rows) == 0
        count_invalid = len(invalid_rows)
        invalid_ids = invalid_rows.index.tolist() if not is_valid else []
        return is_valid, count_invalid, invalid_ids
    
    @staticmethod
    def validate_regex(df: pd.DataFrame, column: str, pattern: str) -> Tuple[bool, int, List]:
        """Valida se valores seguem um padrão regex"""
        df_filtered = df[df[column].notna()]
        invalid_rows = df_filtered[~df_filtered[column].astype(str).str.match(pattern)]
        is_valid = len(invalid_rows) == 0
        count_invalid = len(invalid_rows)
        invalid_ids = invalid_rows.index.tolist() if not is_valid else []
        return is_valid, count_invalid, invalid_ids
    
    @staticmethod
    def validate_uniqueness(df: pd.DataFrame, columns: List[str]) -> Tuple[bool, int, List]:
        """Valida unicidade de valores"""
        duplicates = df[df.duplicated(subset=columns, keep=False)]
        is_valid = len(duplicates) == 0
        count_invalid = len(duplicates)
        invalid_ids = duplicates.index.tolist() if not is_valid else []
        return is_valid, count_invalid, invalid_ids


class ClienteValidator(DataQualityValidator):
    """Validador específico para entidade Cliente"""
    
    def __init__(self):
        super().__init__('CLIENTE')
    
    @staticmethod
    def validar_cpf(cpf: str) -> bool:
        """Valida CPF usando algoritmo oficial"""
        if not cpf or not isinstance(cpf, str):
            return False
        
        # Remove caracteres não numéricos
        cpf = re.sub(r'[^0-9]', '', cpf)
        
        # Verifica se tem 11 dígitos
        if len(cpf) != 11:
            return False
        
        # Verifica se todos os dígitos são iguais
        if cpf == cpf[0] * 11:
            return False
        
        # Calcula primeiro dígito verificador
        soma = sum(int(cpf[i]) * (10 - i) for i in range(9))
        digito1 = 11 - (soma % 11)
        digito1 = 0 if digito1 > 9 else digito1
        
        if int(cpf[9]) != digito1:
            return False
        
        # Calcula segundo dígito verificador
        soma = sum(int(cpf[i]) * (11 - i) for i in range(10))
        digito2 = 11 - (soma % 11)
        digito2 = 0 if digito2 > 9 else digito2
        
        return int(cpf[10]) == digito2
    
    @staticmethod
    def validar_cnpj(cnpj: str) -> bool:
        """Valida CNPJ usando algoritmo oficial"""
        if not cnpj or not isinstance(cnpj, str):
            return False
        
        # Remove caracteres não numéricos
        cnpj = re.sub(r'[^0-9]', '', cnpj)
        
        # Verifica se tem 14 dígitos
        if len(cnpj) != 14:
            return False
        
        # Verifica se todos os dígitos são iguais
        if cnpj == cnpj[0] * 14:
            return False
        
        # Calcula primeiro dígito verificador
        pesos1 = [5, 4, 3, 2, 9, 8, 7, 6, 5, 4, 3, 2]
        soma = sum(int(cnpj[i]) * pesos1[i] for i in range(12))
        digito1 = 11 - (soma % 11)
        digito1 = 0 if digito1 > 9 else digito1
        
        if int(cnpj[12]) != digito1:
            return False
        
        # Calcula segundo dígito verificador
        pesos2 = [6, 5, 4, 3, 2, 9, 8, 7, 6, 5, 4, 3, 2]
        soma = sum(int(cnpj[i]) * pesos2[i] for i in range(13))
        digito2 = 11 - (soma % 11)
        digito2 = 0 if digito2 > 9 else digito2
        
        return int(cnpj[13]) == digito2
    
    def validate_all(self, df: pd.DataFrame) -> Dict:
        """Executa todas as validações para Cliente"""
        logger.info(f"Iniciando validação de {len(df)} registros de Cliente")
        
        total_records = len(df)
        
        # DQ-CLI-001: Completude de Dados Obrigatórios
        required_cols = ['cpf_cnpj', 'nome_completo', 'tipo_pessoa', 'data_cadastro', 'status']
        is_valid, count_invalid, invalid_ids = self.validate_not_null(df, required_cols)
        self.add_validation_result('DQ-CLI-001', {
            'dimension': 'Completude',
            'criticality': 'Crítica',
            'is_valid': is_valid,
            'total_records': total_records,
            'invalid_count': count_invalid,
            'conformity_pct': ((total_records - count_invalid) / total_records * 100) if total_records > 0 else 0,
            'action': 'Rejeitar' if count_invalid > 0 else 'OK'
        })
        
        # DQ-CLI-002: Validação de CPF
        df_pf = df[df['tipo_pessoa'] == 'PF'].copy()
        if len(df_pf) > 0:
            df_pf['cpf_valido'] = df_pf['cpf_cnpj'].apply(self.validar_cpf)
            invalid_cpf = df_pf[~df_pf['cpf_valido']]
            self.add_validation_result('DQ-CLI-002', {
                'dimension': 'Validade',
                'criticality': 'Crítica',
                'is_valid': len(invalid_cpf) == 0,
                'total_records': len(df_pf),
                'invalid_count': len(invalid_cpf),
                'conformity_pct': ((len(df_pf) - len(invalid_cpf)) / len(df_pf) * 100) if len(df_pf) > 0 else 0,
                'action': 'Rejeitar' if len(invalid_cpf) > 0 else 'OK'
            })
        
        # DQ-CLI-003: Validação de CNPJ
        df_pj = df[df['tipo_pessoa'] == 'PJ'].copy()
        if len(df_pj) > 0:
            df_pj['cnpj_valido'] = df_pj['cpf_cnpj'].apply(self.validar_cnpj)
            invalid_cnpj = df_pj[~df_pj['cnpj_valido']]
            self.add_validation_result('DQ-CLI-003', {
                'dimension': 'Validade',
                'criticality': 'Crítica',
                'is_valid': len(invalid_cnpj) == 0,
                'total_records': len(df_pj),
                'invalid_count': len(invalid_cnpj),
                'conformity_pct': ((len(df_pj) - len(invalid_cnpj)) / len(df_pj) * 100) if len(df_pj) > 0 else 0,
                'action': 'Rejeitar' if len(invalid_cnpj) > 0 else 'OK'
            })
        
        # DQ-CLI-004: Unicidade de CPF/CNPJ
        df_ativos = df[df['status'] == 'Ativo']
        is_valid, count_invalid, invalid_ids = self.validate_uniqueness(df_ativos, ['cpf_cnpj'])
        self.add_validation_result('DQ-CLI-004', {
            'dimension': 'Unicidade',
            'criticality': 'Alta',
            'is_valid': is_valid,
            'total_records': len(df_ativos),
            'invalid_count': count_invalid,
            'conformity_pct': ((len(df_ativos) - count_invalid) / len(df_ativos) * 100) if len(df_ativos) > 0 else 0,
            'action': 'Alertar + Deduplicação' if count_invalid > 0 else 'OK'
        })
        
        # DQ-CLI-005: Formato de E-mail
        email_pattern = r'^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Z|a-z]{2,}$'
        df_with_email = df[df['email_principal'].notna()]
        if len(df_with_email) > 0:
            is_valid, count_invalid, invalid_ids = self.validate_regex(df_with_email, 'email_principal', email_pattern)
            self.add_validation_result('DQ-CLI-005', {
                'dimension': 'Validade',
                'criticality': 'Média',
                'is_valid': is_valid,
                'total_records': len(df_with_email),
                'invalid_count': count_invalid,
                'conformity_pct': ((len(df_with_email) - count_invalid) / len(df_with_email) * 100) if len(df_with_email) > 0 else 0,
                'action': 'Alertar + Quarentena' if count_invalid > 0 else 'OK'
            })
        
        # DQ-CLI-006: Score de Crédito em Range Válido
        df_with_score = df[df['score_credito'].notna()]
        if len(df_with_score) > 0:
            is_valid, count_invalid, invalid_ids = self.validate_range(df_with_score, 'score_credito', 0, 1000)
            self.add_validation_result('DQ-CLI-006', {
                'dimension': 'Validade',
                'criticality': 'Média',
                'is_valid': is_valid,
                'total_records': len(df_with_score),
                'invalid_count': count_invalid,
                'conformity_pct': ((len(df_with_score) - count_invalid) / len(df_with_score) * 100) if len(df_with_score) > 0 else 0,
                'action': 'Alertar + Correção' if count_invalid > 0 else 'OK'
            })
        
        logger.info(f"Validação concluída. Total de regras executadas: {len(self.validation_results)}")
        
        return self.get_summary_metrics()
    
    def get_summary_metrics(self) -> Dict:
        """Retorna métricas consolidadas"""
        if not self.validation_results:
            return {}
        
        df_results = self.get_results_summary()
        
        return {
            'entity': self.entity_name,
            'total_rules': len(df_results),
            'passed_rules': len(df_results[df_results['is_valid']]),
            'failed_rules': len(df_results[~df_results['is_valid']]),
            'overall_conformity_pct': df_results['conformity_pct'].mean(),
            'critical_failures': len(df_results[(df_results['criticality'] == 'Crítica') & (~df_results['is_valid'])]),
            'timestamp': datetime.now()
        }


class EventoRedeValidator(DataQualityValidator):
    """Validador específico para entidade Evento de Rede"""
    
    def __init__(self):
        super().__init__('EVENTO_REDE')
    
    def validate_all(self, df: pd.DataFrame) -> Dict:
        """Executa todas as validações para Evento de Rede"""
        logger.info(f"Iniciando validação de {len(df)} registros de Evento de Rede")
        
        total_records = len(df)
        
        # DQ-EVT-001: Intensidade de Sinal em Range Válido
        df_with_signal = df[df['intensidade_sinal_dbm'].notna()]
        if len(df_with_signal) > 0:
            is_valid, count_invalid, invalid_ids = self.validate_range(df_with_signal, 'intensidade_sinal_dbm', -120, -50)
            self.add_validation_result('DQ-EVT-001', {
                'dimension': 'Validade',
                'criticality': 'Alta',
                'is_valid': is_valid,
                'total_records': len(df_with_signal),
                'invalid_count': count_invalid,
                'conformity_pct': ((len(df_with_signal) - count_invalid) / len(df_with_signal) * 100) if len(df_with_signal) > 0 else 0,
                'action': 'Rejeitar' if count_invalid > 0 else 'OK'
            })
        
        # DQ-EVT-002: Velocidade de Download Razoável
        tech_limits = {'3G': 42, '4G': 1000, '5G': 10000}
        invalid_speed = []
        for tech, limit in tech_limits.items():
            df_tech = df[(df['tecnologia'] == tech) & (df['velocidade_download_mbps'].notna())]
            invalid = df_tech[df_tech['velocidade_download_mbps'] > limit]
            invalid_speed.extend(invalid.index.tolist())
        
        self.add_validation_result('DQ-EVT-002', {
            'dimension': 'Validade',
            'criticality': 'Média',
            'is_valid': len(invalid_speed) == 0,
            'total_records': total_records,
            'invalid_count': len(invalid_speed),
            'conformity_pct': ((total_records - len(invalid_speed)) / total_records * 100) if total_records > 0 else 0,
            'action': 'Alertar + Análise' if len(invalid_speed) > 0 else 'OK'
        })
        
        # DQ-EVT-003: Completude de Dados de Geolocalização
        df_geo = df[['latitude', 'longitude']].copy()
        invalid_geo = df_geo[
            (df_geo['latitude'].isna()) | (df_geo['longitude'].isna()) |
            (df_geo['latitude'] < -90) | (df_geo['latitude'] > 90) |
            (df_geo['longitude'] < -180) | (df_geo['longitude'] > 180)
        ]
        
        self.add_validation_result('DQ-EVT-003', {
            'dimension': 'Completude',
            'criticality': 'Média',
            'is_valid': len(invalid_geo) == 0,
            'total_records': total_records,
            'invalid_count': len(invalid_geo),
            'conformity_pct': ((total_records - len(invalid_geo)) / total_records * 100) if total_records > 0 else 0,
            'action': 'Alertar' if len(invalid_geo) > 0 else 'OK'
        })
        
        logger.info(f"Validação concluída. Total de regras executadas: {len(self.validation_results)}")
        
        return self.get_summary_metrics()
    
    def get_summary_metrics(self) -> Dict:
        """Retorna métricas consolidadas"""
        if not self.validation_results:
            return {}
        
        df_results = self.get_results_summary()
        
        return {
            'entity': self.entity_name,
            'total_rules': len(df_results),
            'passed_rules': len(df_results[df_results['is_valid']]),
            'failed_rules': len(df_results[~df_results['is_valid']]),
            'overall_conformity_pct': df_results['conformity_pct'].mean(),
            'critical_failures': len(df_results[(df_results['criticality'] == 'Alta') & (~df_results['is_valid'])]),
            'timestamp': datetime.now()
        }


def generate_quality_report(validators: List[DataQualityValidator], output_path: str = None):
    """Gera relatório consolidado de qualidade"""
    all_results = []
    
    for validator in validators:
        results = validator.get_results_summary()
        if not results.empty:
            all_results.append(results)
    
    if not all_results:
        logger.warning("Nenhum resultado de validação disponível")
        return None
    
    df_report = pd.concat(all_results, ignore_index=True)
    
    if output_path:
        df_report.to_csv(output_path, index=False)
        logger.info(f"Relatório salvo em: {output_path}")
    
    return df_report


if __name__ == "__main__":
    # Exemplo de uso
    print("Framework de Qualidade de Dados")
    print("================================")
    print("Para usar este framework, importe as classes de validação:")
    print("  - ClienteValidator")
    print("  - EventoRedeValidator")
    print("\nExemplo:")
    print("  validator = ClienteValidator()")
    print("  results = validator.validate_all(df_cliente)")
