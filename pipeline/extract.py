'''
A ideia desse arquivo é apenas ler os dados brutos de fora e trazer para a memória do python, convertendo tudo em dataframes
'''

import pandas as pd
import pathlib as pt
from db import get_engine

BASE_DIR = pt.Path(__file__).resolve().parent.parent
RAW_CSV_PATH = BASE_DIR / "data" / "raw" / "viagens_externas.csv"

def extract_viagens_externas(caminho):
    if not caminho.exists(): raise FileNotFoundError("Caminho não existente.")

    df = pd.read_csv(caminho, dtype=str)
    print(len(df))

    return df

def extract_operacional():
    engine = get_engine()
    
    tabelas = ["usuarios", "veiculos", "viagens", "pagamentos", "manutencoes"]
    dados = {}

    for tabela in tabelas:
        query = f'SELECT * FROM operacional.{tabela};'
        aux = pd.read_sql(query, engine)

        dados[tabela] = aux
        print(f'Tabela operacional.{tabela}: {len(aux)} linhas')

    return dados

if __name__ == "__main__":
    df_externo = extract_viagens_externas(RAW_CSV_PATH)
    dados_db = extract_operacional()
    
    print(df_externo)
    print(dados_db)

