#' Ciclo de Transporte de Mineração (Dados Anonimizados)
#'
#' Um conjunto de dados contendo registros detalhados, ciclo a ciclo, de caminhões
#' fora de estrada em uma mina a céu aberto. Os dados foram anonimizados e sofreram
#' perturbações numéricas leves para proteger a confidencialidade da operação original.
#'
#' @format Um data frame (tibble) com as seguintes variáveis:
#' \describe{
#'   \item{id_ciclo}{Identificador sequencial único do ciclo.}
#'   \item{data_hora}{Data e hora do início do ciclo (timestamp).}
#'   \item{turno}{Turno de trabalho da operação.}
#'   \item{equipe}{Turma de operadores.}
#'   \item{frota}{Modelo do equipamento de transporte (ex: CAT 797F).}
#'   \item{id_caminhao}{Identificador anonimizado do caminhão.}
#'   \item{origem}{Local de carregamento (Frente de Lavra).}
#'   \item{destino}{Local de basculamento.}
#'   \item{material}{Tipo de material transportado.}
#'   \item{massa_transportada}{Carga útil efetiva em toneladas (Payload Real).}
#'   \item{carga_alvo}{Meta de carga para o equipamento (Payload Target).}
#'   \item{fator_carga}{Fator de ajuste da balança.}
#'   \item{TVV}{Tempo de Viagem Vazio (min).}
#'   \item{TFC}{Tempo de Fila na Carga (min).}
#'   \item{TMC}{Tempo de Manobra na Carga (min).}
#'   \item{TC}{Tempo de Carregamento (min).}
#'   \item{TVC}{Tempo de Viagem Cheio (min).}
#'   \item{TFB}{Tempo de Fila no Basculamento (min).}
#'   \item{TMB}{Tempo de Manobra no Basculamento (min).}
#'   \item{TB}{Tempo de Basculamento (min).}
#'   \item{tempo_ciclo_min}{Tempo total do ciclo em minutos.}
#'   \item{tempo_fixo}{Soma dos tempos parados e de manobra (exclui viagens).}
#'   \item{dmt_vazio}{Distância Média de Transporte no trecho vazio (km).}
#'   \item{dmt_cheio}{Distância Média de Transporte no trecho cheio (km).}
#'   \item{dmt_total}{Distância total percorrida no ciclo (km).}
#'   \item{vel_vazio}{Velocidade média vazio (km/h).}
#'   \item{vel_cheio}{Velocidade média cheio (km/h).}
#' }
#' @source Dados internos da empresa (confidencial), processados para fins didáticos.
"ciclo_transporte"

#' Histórico Diário de Indicadores (2020-2022)
#'
#' Dataset agregado diariamente contendo KPIs de disponibilidade, utilização,
#' produção e detalhamento de horas para frotas de carga e transporte.
#'
#' @format Um data frame com as seguintes variáveis principais:
#' \describe{
#'   \item{data}{Data do registro.}
#'   \item{id_equipamento}{Identificador anonimizado do equipamento.}
#'   \item{DF}{Disponibilidade Física (%).}
#'   \item{UF}{Utilização Física (%).}
#'   \item{HC}{Horas Calendário.}
#'   \item{HD}{Horas Disponíveis.}
#'   \item{HT}{Horas Trabalhadas.}
#'   \item{HM}{Horas Totais de Manutenção.}
#'   \item{HMC}{Horas de Manutenção Corretiva.}
#'   \item{HMP}{Horas de Manutenção Preventiva.}
#'   \item{MPS}{Preventiva Sistemática.}
#'   \item{MPNS}{Preventiva Não Sistemática.}
#'   \item{HEF}{Horas Efetivas.}
#'   \item{HO}{Horas Ociosas.}
#'   \item{massa_contabil}{Massa total movimentada no dia (ton).}
#'   \item{num_viagens}{Número total de viagens.}
#'   \item{produtividade}{Produtividade horária (ton/h).}
#'   \item{dmt}{Distância Média de Transporte (km).}
#'   \item{dist_total}{Distância total percorrida (km).}
#'   \item{vel_media}{Velocidade média global (km/h).}
#'   \item{...}{Diversas outras variáveis de tempos médios e faixas de carga.}
#' }
#' @source Dados internos anonimizados de operação mineira (2020-2022).
"indicadores_diarios"
