import sys
from pathlib import Path
import pandas as pd
import matplotlib.pyplot as plt

BASE_DIR = Path(__file__).resolve().parent.parent
sys.path.append(str(BASE_DIR / "pipeline"))

from db import get_engine

OUTPUT_DIR = BASE_DIR / 'analysis' / 'graficos'
OUTPUT_DIR.mkdir(parents=True, exist_ok=True)

def grafico_receita_modalidade(engine):
    consulta = """
        SELECT *
        FROM analytics.vw_kpi_receita_modalidade
        ORDER BY receita_aprovada DESC;
    """
        
    df = pd.read_sql(consulta, engine)

    plt.figure(figsize=(8, 5))
    plt.bar(df['tipo_veiculo'], df['receita_aprovada'], color='#2E86AB')
    plt.title('Receita aprovada por modalidade')
    plt.xlabel('tipo_veiculo')
    plt.ylabel('receita_aprovada (R$)')
    plt.tight_layout()

    plt.savefig(OUTPUT_DIR / 'receita_modalidade.png')
    plt.close()

def grafico_status_pagamentos(engine):
    consulta = """
        SELECT *
        FROM analytics.vw_kpi_pagamentos_status
        ORDER BY qtd_viagens DESC;
    """
        
    df = pd.read_sql(consulta, engine)

    plt.figure(figsize=(6, 6))
    plt.pie(df['qtd_viagens'], labels=df['status_pagamento'], autopct='%1.1f%%')
    plt.title("Viagens por status de pagamento")
    plt.tight_layout()

    plt.savefig(OUTPUT_DIR / 'pagamentos_por_status.png')
    plt.close()

def main():
    engine = get_engine()
    grafico_receita_modalidade(engine)
    grafico_status_pagamentos(engine)
    print(f'Gráficos salvos em {OUTPUT_DIR}')

if __name__ == '__main__':
    main()