# Verificação de completude de cada currículo: compara o que foi listado
# no PDF com o bloco "Totais de produção" do próprio CV. A impressão do
# Lattes aplica filtro de período à lista, mas NÃO aos totais; então
# "listados < total" indica PDF filtrado (ou item perdido pelo parser).

indicadores_completude <- list(
  list(rotulo = "Artigos em periódicos", totais = "^Artigos completos publicados em peri",
       tabela = "producao", filtro = function(d) grepl("^Artigos completos", d$secao)),
  list(rotulo = "Capítulos de livros", totais = "^Capítulos de livros",
       tabela = "producao", filtro = function(d) grepl("^Capítulos", d$secao)),
  list(rotulo = "Trabalhos em anais", totais = "^Trabalhos (publicados|completos).* anais",
       tabela = "producao", filtro = function(d) grepl("anais", d$secao)),
  list(rotulo = "Apresentações de trabalho", totais = "^Apresentações de trabalho",
       tabela = "producao", filtro = function(d) grepl("^Apresenta", d$secao)),
  list(rotulo = "Orientações concluídas", totais = "^Orientação concluída",
       tabela = "orientacoes", filtro = function(d) grepl("concluídas", d$grupo)),
  list(rotulo = "Orientações em andamento", totais = "^Orientação em andamento",
       tabela = "orientacoes", filtro = function(d) grepl("andamento", d$grupo)),
  list(rotulo = "Bancas de trabalhos de conclusão", totais = "^Participação em banca de trabalhos de conclusão",
       tabela = "bancas", filtro = function(d) grepl("trabalhos de conclusão", d$grupo) & !grepl("qualificação de mestrado", d$secao)),  # Totais do Lattes não contam qualificação de mestrado
  list(rotulo = "Participações em eventos", totais = "^Participações em eventos",
       tabela = "eventos", filtro = function(d) rep(TRUE, nrow(d)))
)

#' Uma linha por docente x indicador: listados no PDF vs totais do CV.
verificar_completude <- function(dados) {
  ids <- dados$docente$lattes_id
  tot <- dados$totais
  out <- lapply(ids, function(id) {
    do.call(rbind, lapply(indicadores_completude, function(ind) {
      t <- if (nrow(tot)) tot[tot$lattes_id == id & grepl(ind$totais, tot$item), ] else tot
      d <- dados[[ind$tabela]]
      n_lis <- if (is.null(d) || !nrow(d)) 0L else { d <- d[d$lattes_id == id, ]; sum(ind$filtro(d)) }
      data.frame(lattes_id = id, indicador = ind$rotulo,
                 total_cv = if (nrow(t)) sum(t$n) else NA_integer_, listados = n_lis)
    }))
  })
  out <- do.call(rbind, out)
  out$ok <- is.na(out$total_cv) | out$listados >= out$total_cv
  out
}

#' Resumo por docente: status do arquivo para o período configurado.
status_curriculos <- function(dados, periodo_inicio, dias_desatualizado) {
  comp <- verificar_completude(dados)
  doc <- dados$docente
  art <- dados$producao
  do.call(rbind, lapply(seq_len(nrow(doc)), function(i) {
    id <- doc$lattes_id[i]
    c_i <- comp[comp$lattes_id == id, ]
    anos <- if (nrow(art)) art$ano[art$lattes_id == id] else integer()
    menor <- if (length(anos)) min(anos, na.rm = TRUE) else NA
    completo <- all(c_i$ok)  # sem Totais (página pública) fica TRUE; o status abaixo trata
    fonte_xml <- identical(doc$fonte[i], "xml")
    fonte_web <- identical(doc$fonte[i], "web")
    dg <- dados$diagnostico
    dg <- if (!is.null(dg) && nrow(dg)) dg[dg$lattes_id == id, ] else dg
    saltos <- if (fonte_web && !is.null(dg) && "orfaos" %in% names(dg)) max(c(0, dg$orfaos), na.rm = TRUE) else 0
    status <- if (fonte_xml) "completo (XML)"
      else if (fonte_web && saltos == 0) "completo (página pública)"
      else if (fonte_web) "página pública: revisar numeração"
      else if (completo) "completo"
      else if (!is.na(menor) && menor <= periodo_inicio) "filtrado, cobre o período"
      else "incompleto para o período"
    dias <- as.numeric(Sys.Date() - doc$atualizacao[i])
    data.frame(lattes_id = id, nome = doc$nome[i], atualizacao = doc$atualizacao[i],
               dias_sem_atualizar = dias, desatualizado = dias > dias_desatualizado,
               producao_mais_antiga = menor, status = status,
               faltando = paste(sprintf("%s (%d de %d)", c_i$indicador[!c_i$ok],
                                        c_i$listados[!c_i$ok], c_i$total_cv[!c_i$ok]), collapse = "; "),
               stringsAsFactors = FALSE)
  }))
}
