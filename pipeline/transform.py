'''
A ideia aqui é limpar todas as "sujeiras" que estão no dataframe q vieram do csv
'''
import pandas as pd
from extract import extract_viagens_externas, RAW_CSV_PATH

def limpar_viagens_externas(df_bruto):
    df = df_bruto.copy()
    df = df.drop_duplicates(subset=["id_externo"])

    colunas = ["id_externo", "usuario_email", "tipo_veiculo", "inicio_em", "fim_em", "valor", "status_pagamento"]
    colunas_numericas = ["valor"]
    colunas_basicas = ["usuario_email", "tipo_veiculo", "status_pagamento"]
    colunas_datetime = ["inicio_em", "fim_em"]

    for coluna in colunas:
        if coluna in colunas_basicas:
            df[coluna] = df[coluna].str.strip().str.lower()
        elif coluna == "id_externo":
            df[coluna] = df[coluna].str.strip()
        elif coluna in colunas_numericas:
            df[coluna] = df[coluna].str.strip().str.replace(",", ".", regex=False)
            df[coluna] = pd.to_numeric(df[coluna], errors="coerce")
        elif coluna in colunas_datetime:
            df[coluna] = df[coluna].str.strip()
            df[coluna] = pd.to_datetime(df[coluna], errors="coerce")

    df["duracao_min"] = (df["fim_em"] - df["inicio_em"]).dt.total_seconds() / 60

    df = df.dropna(subset=["usuario_email"])
    
    return df

def main():
    df_bruto = extract_viagens_externas(RAW_CSV_PATH)
    df_limpo = limpar_viagens_externas(df_bruto)

    print(df_limpo)
    print(df_limpo.dtypes)

if __name__ == "__main__":
    main()