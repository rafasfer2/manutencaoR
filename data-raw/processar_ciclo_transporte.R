## data-raw/processar_ciclo_transporte.R

library(tidyverse)
library(readxl)
library(lubridate)
library(fs)

# --- CONFIGURAÇÃO ---
caminho_real <- "K:/Meu Drive/github/Dados_Confidenciais/dados_brutos_ciclo.xlsx"

if (!file.exists(caminho_real)) { stop("Arquivo não encontrado!") }

# --- LEITURA ---
dados_brutos <- read_excel(caminho_real)

# --- LIMPEZA ---
set.seed(123)

ciclo_transporte <- dados_brutos %>%
  filter(FrotaTr %in% c("CAT 797F", "CAT 793D")) %>%
  mutate(data_hora = as_datetime(DataHoraCarga)) %>%
  filter(data_hora >= as_datetime("2024-06-01"),
         data_hora <= as_datetime("2024-08-31")) %>%

  transmute(
    # 1. Identificação
    id_ciclo = row_number(),
    data_hora = data_hora,
    turno = Turno,
    equipe = Turma,
    frota = FrotaTr,
    id_caminhao_real = EqptoTr, # Será anonimizado

    # 2. Localização (NOVO: Permite agrupar estatísticas por frente de lavra)
    origem = Origem,    # Ex: Frente Sul
    destino = Destino,  # Ex: Britador 01

    # 3. Carga e Produção
    material = Material,
    massa_transportada = Tons,
    carga_alvo = MaxTr,
    fator_carga = FatorCarga,

    # 4. Tempos (Ciclo Detalhado)
    TVV = TpVz,    # Viagem Vazio
    TFC = FlCg,    # Fila Carga
    TMC = MnbCg,   # Manobra Carga
    TC  = TpCg,    # Carregamento
    TVC = TpCh,    # Viagem Cheio
    TFB = FlBc,    # Fila Báscula
    TMB = MnbBc,   # Manobra Báscula
    TB  = TpBc,    # Basculamento

    # 5. Totais
    tempo_ciclo_min = TpCiclo,
    tempo_fixo      = TpFixo,

    # 6. Distâncias e Velocidades (CRUCIAL PARA CÁLCULOS AVANÇADOS)
    dmt_vazio = DmtVz,
    dmt_cheio = DmtCh,
    dmt_total = Dmt,

    vel_vazio = VelVz,
    vel_cheio = VelCh, # Adicionado: Importante para comparar performance

    # 7. TKPH (Opcional: O aluno pode calcular, mas trazer o valor do sistema ajuda a validar)
    tkph_sistema = DmtChxTons # Se existir essa coluna
  ) %>%

  # --- ANONIMIZAÇÃO ---
  mutate(
    id_caminhao = paste0("CAM-", sprintf("%03d", as.numeric(as.factor(id_caminhao_real)))),
    data_hora = data_hora - years(1),

    # Perturbação (+- 2%)
    across(where(is.numeric), ~ .x * runif(n(), 0.98, 1.02)),

    # Arredondamento
    across(where(is.numeric), ~ round(.x, 2))
  ) %>%
  select(-id_caminhao_real)

# --- SALVAR ---
usethis::use_data(ciclo_transporte, overwrite = TRUE)
fs::dir_create("inst/extdata")
write_csv(ciclo_transporte, "inst/extdata/ciclo_transporte.csv")
message("Base completa processada!")
