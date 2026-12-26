'''
A ideia aqui é pegar o dataframe limpo e salvar em um csv limpo e em uma nova tabela no schema staging lá do Postgresql
'''
import logging
from pathlib import Path
from db import get_engine
from extract import extract_viagens_externas, RAW_CSV_PATH
from transform import limpar_viagens_externas

PROCESSED_CSV_PATH = Path(__file__).resolve().parent.parent / "data" / "processed" / "viagens_externas_limpas.csv"
LOG_PATH = Path(__file__).resolve().parent.parent / "logs" / "pipeline.log"

def load_csv(df, caminho):
    caminho.parent.mkdir(parents=True, exist_ok=True)
    df.to_csv(caminho, index=False)

    logging.info(f"[LOAD CSV] {caminho.name}: {len(df)} linhas salvas")

def load_staging(df, nome_tabela="viagens_externas"):
    engine = get_engine()

    df.to_sql(name=nome_tabela, con=engine, schema='staging', if_exists='replace', index=False)

    logging.info(f"[LOAD STAGING] staging.{nome_tabela}: {len(df)} linhas carregadas")

def configurar_log():
    LOG_PATH.parent.mkdir(parents=True, exist_ok=True)

    logging.basicConfig(level=logging.INFO, format='%(asctime)s | %(levelname)s | %(message)s', handlers=[logging.FileHandler(LOG_PATH, encoding='utf-8'), logging.StreamHandler(),])

def main():
    configurar_log()

    try:
        df_bruto = extract_viagens_externas(RAW_CSV_PATH)
        df_limpo = limpar_viagens_externas(df_bruto)

        load_csv(df_limpo, PROCESSED_CSV_PATH)
        load_staging(df_limpo)
    except Exception as e:
        logging.error(f'Falha no pipeline: {e}')

if __name__ == "__main__":
    main()