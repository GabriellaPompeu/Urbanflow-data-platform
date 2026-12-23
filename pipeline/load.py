'''
A ideia aqui é pegar o dataframe limpo e salvar em um csv limpo e em uma nova tabela no schema staging lá do Postgresql
'''

import pandas as pd
from pathlib import Path
from db import get_engine
from extract import extract_viagens_externas, RAW_CSV_PATH
from transform import limpar_viagens_externas

PROCESSED_CSV_PATH = Path(__file__).resolve().parent.parent

def load_csv(df, caminho):
    ...

def load_staging(df, nome_tabela="viagens_externas"):
    ...

def main():
    ...

if __name__ == "__main__":
    main()