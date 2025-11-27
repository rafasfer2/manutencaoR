## data-raw/processar_indicadores_diarios.R

library(tidyverse)
library(readxl)
library(janitor)
library(fs)
library(lubridate)

# --- 1. CONFIGURAÇÃO ---
# Caminho para o arquivo no seu Google Drive (K:)
caminho_real <- "K:/Meu Drive/github/Dados_Confidenciais/historico_frota_2020_2022.xlsx"

if (!file.exists(caminho_real)) {
  stop(paste("Arquivo não encontrado em:", caminho_real))
}

# --- 2. LEITURA ---
dados_brutos <- read_excel(caminho_real)

# --- 3. LIMPEZA E TRATAMENTO ---
set.seed(999) # Semente para garantir que os dados aleatórios sejam sempre iguais

indicadores_diarios <- dados_brutos %>%
  # A. Padronização dos nomes (Gera a lista que você me mandou)
  clean_names() %>%

  # B. Mapeamento Exato (Baseado na sua lista [1] "basculamento"...)
  transmute(
    # --- IDENTIFICAÇÃO ---
    data = as.Date(data),
    id_equipamento_real = equipamento,

    # --- INDICADORES PERCENTUAIS ---
    DF = df,
    UF = uf,
    ociosidade_perc = percent_ociosidade,

    # --- HORAS (Categorias de Tempo) ---
    HC   = hc_hora_calendario,
    HD   = hd_hora_disponivel,
    HT   = ht_hora_trabalhada,

    # Manutenção
    HM   = hm_hora_manutencao,
    HMC  = hmc_hora_manutencao_corretiva,

    # CORREÇÃO: Nomes exatos conforme sua lista
    HMCT = hmct_hora_de_manutencao_corretiva_total,
    HMP  = hmp_hora_de_manutencao_preventiva,

    MPS  = mps_hora_manutencao_preventiva_sistematica,
    MPNS = mpns_hora_manutencao_preventiva_nao_sistematica,
    HAC  = hac_hora_acidente,

    # Operacional / Improdutivo
    HEF  = hef_hora_efetiva,
    HAO  = hao_hora_de_atraso_operacional,
    HO   = ho_hora_ociosa,
    HOI  = hoi_ociosa_interna,
    HOE  = hoe_ociosa_externa,
    HNA  = hna,

    # Classificação de Trabalho
    HTP  = htp_hora_trabalhada_produtiva,
    HTNP = htnp_hora_trabalhada_nao_produtiva,
    HTI  = hti_hora_trabalhada_de_infra,
    HTD  = htd_hora_trabalhada_diversa,

    # --- PRODUÇÃO ---
    massa_contabil = carga_contabil,
    massa_media = carga_media,
    num_viagens = n_cargas,
    produtividade = produtividade,

    # Detalhe de Cargas
    n_cargas_auto = n_cargas_automaticas,
    n_cargas_manuais = n_cargas_manuais,
    # Faixas de carga (útil para histogramas)
    n_cargas_fx1 = n_cargas_faixa_1,
    n_cargas_fx2 = n_cargas_faixa_2,
    n_cargas_fx3 = n_cargas_faixa_3,
    n_cargas_fx4 = n_cargas_faixa_4,
    n_cargas_fx5 = n_cargas_faixa_5,

    # --- DISTÂNCIAS E VELOCIDADES ---
    dmt = dmt,
    dist_total = total_distancia_percorrida,
    dist_cheio = distancia_percorrida_cheia,
    dist_vazio = distancia_percorrida_vazio,
    fator_dmt1 = fator_dmt1,
    fator_dmt2 = fator_dmt2,

    vel_media = vel_med,
    vel_cheio = vel_cheio,
    vel_vazio = vel_vazio,
    relacao_km = relacao_km_cheio_km_vazio,

    # --- TEMPOS MÉDIOS ---
    tempo_ciclo = tempo_ciclo,
    ciclo_medio = ciclo_medio,
    tempo_carregamento = tempo_carregamento,
    tempo_basculo = tempo_basculo,
    tempo_manobra = tempo_manobra,
    tempo_fila = tempo_fila,
    tempo_espera_basculo = tempo_espera_basculo, # Tempo fila basculo
    tempo_fila_britador = tempo_fila_britador,
    tempo_fila_carga = fila_carga, # Atenção aqui: o clean_names gerou 'fila_carga' ou 'tempo_fila_carga'?
    # Pela sua lista item [16] é "fila_carga", então:
    tempo_fila_carga_val = fila_carga,

    tempo_movendo_cheio = tempo_movendo_cheio,
    tempo_movendo_vazio = tempo_movendo_vazio,

    # Contagens
    viagens_britador = viagens_britador,
    viagens_validas = viagens_validas,

    # Outros
    manobra = manobra,
    ociosidade = ociosidade,
    ro = ro
  ) %>%

  # C. ANONIMIZAÇÃO E SEGURANÇA
  mutate(
    # Mascarar Equipamentos (Ex: TR-001)
    id_equipamento = as.numeric(as.factor(id_equipamento_real)),
    id_equipamento = paste0("TR-", sprintf("%03d", id_equipamento)),

    # Deslocar datas (Voltar 1 ano para descaracterizar período real)
    data = data - years(1),

    # Perturbação Numérica (+- 1%) para proteger dados estratégicos
    across(
      c(DF, UF, produtividade, massa_contabil, dist_total, HC, HT, HM, HMC, HMP),
      ~ .x * runif(n(), 0.99, 1.01)
    ),

    # Arredondamento
    across(where(is.numeric), ~ round(.x, 2))
  ) %>%

  # Remover coluna real
  select(-id_equipamento_real) %>%

  # Remover dias inválidos (sem Hora Calendário)
  filter(HC > 0)

# --- 4. SALVAR ---

# A. Dataset nativo (.rda)
usethis::use_data(indicadores_diarios, overwrite = TRUE)

# B. Arquivo CSV para exercícios
fs::dir_create("inst/extdata")
write_csv(indicadores_diarios, "inst/extdata/indicadores_diarios.csv")

message("Dataset 'indicadores_diarios' processado e salvo com sucesso!")
