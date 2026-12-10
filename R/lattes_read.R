# Ponto de entrada único: ler_lattes() escolhe o leitor pela extensão.
# Trocar PDF por XML não muda nada a jusante, porque os dois leitores
# devolvem as mesmas tabelas (validadas por validar_esquema()).

esquema_lattes <- function() {
  list(
    docente = c("lattes_id", "nome", "atualizacao", "resumo", "fonte"),
    producao = c("lattes_id", "secao", "titulo", "autores", "veiculo", "ano", "natureza", "doi"),
    orientacoes = c("lattes_id", "grupo", "secao", "aluno", "titulo", "ano", "curso", "instituicao"),
    bancas = c("lattes_id", "secao", "aluno", "titulo", "ano", "curso", "instituicao"),
    projetos = c("lattes_id", "inicio", "fim", "titulo", "natureza", "situacao", "financiadores")
  )
}

validar_esquema <- function(x) {
  esq <- esquema_lattes()
  for (nm in names(esq)) {
    df <- x[[nm]]
    if (is.null(df) || !nrow(df)) next
    falta <- setdiff(esq[[nm]], names(df))
    if (length(falta)) stop(sprintf("Tabela '%s' sem colunas: %s", nm, paste(falta, collapse = ", ")))
  }
  x
}

ler_lattes <- function(path) {
  ext <- tolower(tools::file_ext(path))
  switch(ext,
    pdf = if (eh_formato_web(path)) ler_lattes_web(path) else ler_lattes_pdf(path),
    txt = ler_lattes_web(path),
    xml = ler_lattes_xml(path),
    zip = ler_lattes_xml(path),
    stop("Formato não suportado: ", ext)
  )
}

# Lê todos os currículos de uma pasta (qualquer nome de arquivo).
# Se houver mais de um arquivo do mesmo docente (mesmo Lattes ID), usa o de
# atualização mais recente; empate -> XML, depois o PDF com mais itens. O inventário fica em
# $arquivos, para a página "Atualização" mostrar o que foi usado e descartado.
ler_pasta_lattes <- function(dir) {
  arqs <- list.files(dir, pattern = "\\.(pdf|xml|zip|txt)$", full.names = TRUE, ignore.case = TRUE)
  if (!length(arqs)) stop("Nenhum currículo em ", dir)
  cvs <- lapply(arqs, function(a) {
    tryCatch(ler_lattes(a), error = function(e) {
      warning(sprintf("Falha ao ler %s: %s", basename(a), conditionMessage(e)), call. = FALSE)
      list(erro = conditionMessage(e))
    })
  })
  inv <- do.call(rbind, Map(function(a, cv) {
    if (!is.null(cv$erro)) return(data.frame(arquivo = basename(a), lattes_id = NA, nome = NA,
      atualizacao = as.Date(NA), fonte = tools::file_ext(a), n_itens = 0L, usado = FALSE, motivo = paste("Erro:", cv$erro)))
    data.frame(arquivo = basename(a), lattes_id = cv$docente$lattes_id, nome = cv$docente$nome,
               atualizacao = cv$docente$atualizacao, fonte = cv$docente$fonte,
               n_itens = sum(vapply(cv[c("producao", "orientacoes", "bancas")], function(d) if (is.null(d)) 0L else nrow(d), 0L)),
               usado = NA, motivo = NA)
  }, arqs, cvs))
  ok <- !is.na(inv$lattes_id)
  # Empate de data: XML primeiro, depois o PDF com mais itens (o menos filtrado)
  ordem <- order(inv$lattes_id, -as.numeric(inv$atualizacao), inv$fonte != "xml", -inv$n_itens)
  escolhido <- ordem[ok[ordem]][!duplicated(inv$lattes_id[ordem[ok[ordem]]])]
  inv$usado[ok] <- FALSE
  inv$usado[escolhido] <- TRUE
  inv$motivo[ok & !inv$usado] <- "Substituído: há versão mais recente, XML ou PDF mais completo do mesmo docente"
  inv$motivo[inv$usado] <- "Em uso"
  cvs <- cvs[escolhido]
  tabelas <- unique(unlist(lapply(cvs, names)))
  out <- stats::setNames(lapply(tabelas, function(t) {
    dfs <- Filter(function(d) !is.null(d) && nrow(d) > 0, lapply(cvs, `[[`, t))
    if (!length(dfs)) return(data.frame())
    cols <- unique(unlist(lapply(dfs, names)))
    do.call(rbind, lapply(dfs, function(d) { d[setdiff(cols, names(d))] <- NA; d[cols] }))
  }), tabelas)
  out$arquivos <- inv
  out
}
