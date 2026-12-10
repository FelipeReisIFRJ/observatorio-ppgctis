# Leitor do Currículo Lattes em XML (exportação oficial: "Exportar > XML",
# que baixa um .zip com curriculo.xml).
#
# ATENÇÃO: escrito a partir da estrutura conhecida do XML do Lattes
# (CURRICULO-VITAE > PRODUCAO-BIBLIOGRAFICA, PRODUCAO-TECNICA,
# OUTRA-PRODUCAO, DADOS-COMPLEMENTARES) e ainda NÃO validado contra um
# arquivo real deste programa. É genérico de propósito: procura o nó
# "DADOS-BASICOS-*" de cada item e pega o primeiro atributo TITULO-* e ANO-*,
# então tolera pequenas diferenças de nomes entre versões. Rode
# tests/testthat/test_lattes_xml.R com um XML real antes de confiar nele.

ler_xml_lattes_raw <- function(path) {
  if (!requireNamespace("xml2", quietly = TRUE)) stop("Instale o pacote 'xml2'.")
  if (grepl("\\.zip$", path, ignore.case = TRUE)) {
    tmp <- tempfile(); dir.create(tmp)
    utils::unzip(path, exdir = tmp)
    path <- list.files(tmp, pattern = "\\.xml$", full.names = TRUE, recursive = TRUE)[1]
  }
  # O XML do Lattes declara ISO-8859-1; xml2 respeita a declaração.
  xml2::read_xml(path)
}

attr_por_prefixo <- function(no, prefixos) {
  a <- xml2::xml_attrs(no)
  for (p in prefixos) {
    k <- grep(paste0("^", p), names(a), value = TRUE)
    k <- k[nzchar(a[k])]
    if (length(k)) return(unname(a[k[1]]))
  }
  NA_character_
}

item_xml <- function(no) {
  basicos <- xml2::xml_find_first(no, "./*[starts-with(name(), 'DADOS-BASICOS')]")
  detalhe <- xml2::xml_find_first(no, "./*[starts-with(name(), 'DETALHAMENTO')]")
  autores <- xml2::xml_find_all(no, "./AUTORES")
  ordem <- suppressWarnings(as.integer(xml2::xml_attr(autores, "ORDEM-DE-AUTORIA")))
  nomes <- xml2::xml_attr(autores, "NOME-PARA-CITACAO")
  nomes <- sub(";.*$", "", nomes)[order(ordem)]
  data.frame(
    secao = xml2::xml_name(no),
    titulo = attr_por_prefixo(basicos, c("TITULO-DO-ARTIGO", "TITULO-DO-CAPITULO", "TITULO-DO-LIVRO",
                                         "TITULO-DO-TRABALHO", "TITULO-DO-TEXTO", "TITULO")),
    ano = suppressWarnings(as.integer(attr_por_prefixo(basicos, c("ANO")))),
    natureza = attr_por_prefixo(basicos, c("NATUREZA", "TIPO")),
    veiculo = if (inherits(detalhe, "xml_missing")) NA_character_ else
      attr_por_prefixo(detalhe, c("TITULO-DO-PERIODICO", "TITULO-DO-JORNAL", "TITULO-DO-LIVRO",
                                  "NOME-DO-EVENTO", "TITULO-DOS-ANAIS", "NOME-DA-EDITORA")),
    doi = attr_por_prefixo(basicos, c("DOI")),
    url = attr_por_prefixo(basicos, c("HOME-PAGE")),
    autores = if (length(nomes)) paste(nomes, collapse = "; ") else NA_character_,
    texto = NA_character_, revisar = FALSE,
    stringsAsFactors = FALSE)
}

itens_xml <- function(doc, xpath) {
  nos <- xml2::xml_find_all(doc, xpath)
  if (!length(nos)) return(data.frame())
  do.call(rbind, lapply(nos, item_xml))
}

orientacoes_xml <- function(doc) {
  nos <- xml2::xml_find_all(doc, "//ORIENTACOES-CONCLUIDAS/* | //ORIENTACOES-EM-ANDAMENTO/*")
  if (!length(nos)) return(data.frame())
  do.call(rbind, lapply(nos, function(no) {
    b <- xml2::xml_find_first(no, "./*[starts-with(name(), 'DADOS-BASICOS')]")
    d <- xml2::xml_find_first(no, "./*[starts-with(name(), 'DETALHAMENTO')]")
    situacao <- if (grepl("ANDAMENTO", xml2::xml_name(xml2::xml_parent(no)))) "em andamento" else "concluídas"
    tipo <- attr_por_prefixo(d, "TIPO-DE-ORIENTACAO")
    data.frame(
      grupo = paste("Orientações e supervisões", situacao),
      secao = paste(xml2::xml_name(no), if (!is.na(tipo) && grepl("CO_", tipo)) "co-orientador" else "orientador principal"),
      aluno = attr_por_prefixo(d, c("NOME-DO-ORIENTADO", "NOME-DO-ALUNO")),
      titulo = attr_por_prefixo(b, "TITULO"),
      ano = suppressWarnings(as.integer(attr_por_prefixo(b, "ANO"))),
      curso = attr_por_prefixo(d, "NOME-DO-CURSO"),
      instituicao = attr_por_prefixo(d, "NOME-DA-INSTITUICAO"),
      financiadora = attr_por_prefixo(d, "NOME-DA-AGENCIA"),
      texto = NA_character_, revisar = FALSE, stringsAsFactors = FALSE)
  }))
}

bancas_xml <- function(doc) {
  nos <- xml2::xml_find_all(doc, "//PARTICIPACAO-EM-BANCA-TRABALHOS-CONCLUSAO/* | //PARTICIPACAO-EM-BANCA-JULGADORA/*")
  if (!length(nos)) return(data.frame())
  do.call(rbind, lapply(nos, function(no) {
    b <- xml2::xml_find_first(no, "./*[starts-with(name(), 'DADOS-BASICOS')]")
    d <- xml2::xml_find_first(no, "./*[starts-with(name(), 'DETALHAMENTO')]")
    part <- xml2::xml_attr(xml2::xml_find_all(no, "./PARTICIPANTE-BANCA"), "NOME-PARA-CITACAO")
    data.frame(
      secao = sub("^PARTICIPACAO-EM-BANCA-DE-", "", xml2::xml_name(no)),
      membros = if (length(part)) paste(part, collapse = "; ") else NA_character_,
      aluno = attr_por_prefixo(d, "NOME-DO-CANDIDATO"),
      titulo = attr_por_prefixo(b, "TITULO"),
      ano = suppressWarnings(as.integer(attr_por_prefixo(b, "ANO"))),
      curso = attr_por_prefixo(d, "NOME-CURSO"),
      instituicao = attr_por_prefixo(d, "NOME-INSTITUICAO"),
      texto = NA_character_, revisar = FALSE, stringsAsFactors = FALSE)
  }))
}

projetos_xml <- function(doc) {
  nos <- xml2::xml_find_all(doc, "//PROJETO-DE-PESQUISA")
  if (!length(nos)) return(data.frame())
  p <- data.frame(
    inicio = as.integer(xml2::xml_attr(nos, "ANO-INICIO")),
    fim = suppressWarnings(as.integer(xml2::xml_attr(nos, "ANO-FIM"))),
    titulo = xml2::xml_attr(nos, "NOME-DO-PROJETO"),
    descricao = xml2::xml_attr(nos, "DESCRICAO-DO-PROJETO"),
    situacao = xml2::xml_attr(nos, "SITUACAO"),
    natureza = xml2::xml_attr(nos, "NATUREZA"),
    integrantes = vapply(nos, function(n) paste(xml2::xml_attr(xml2::xml_find_all(n, ".//INTEGRANTES-DO-PROJETO"), "NOME-COMPLETO"), collapse = "; "), ""),
    financiadores = vapply(nos, function(n) paste(xml2::xml_attr(xml2::xml_find_all(n, ".//FINANCIADOR-DO-PROJETO"), "NOME-INSTITUICAO"), collapse = ", "), ""),
    stringsAsFactors = FALSE)
  p[!duplicated(paste(p$inicio, p$titulo)), ]
}

ler_lattes_xml <- function(path) {
  doc <- ler_xml_lattes_raw(path)
  cv <- xml2::xml_find_first(doc, "//CURRICULO-VITAE")
  gerais <- xml2::xml_find_first(doc, "//DADOS-GERAIS")
  lid <- xml2::xml_attr(cv, "NUMERO-IDENTIFICADOR")
  atu <- xml2::xml_attr(cv, "DATA-ATUALIZACAO")
  docente <- data.frame(
    lattes_id = lid, nome = xml2::xml_attr(gerais, "NOME-COMPLETO"),
    atualizacao = as.Date(atu, "%d%m%Y"),
    resumo = xml2::xml_attr(xml2::xml_find_first(doc, "//RESUMO-CV"), "TEXTO-RESUMO-CV-RH"),
    fonte = "xml", arquivo = basename(path), stringsAsFactors = FALSE)
  citas <- strsplit(xml2::xml_attr(gerais, "NOME-EM-CITACOES-BIBLIOGRAFICAS"), ";", fixed = TRUE)[[1]]

  prod <- rbind(
    itens_xml(doc, "//PRODUCAO-BIBLIOGRAFICA//*[starts-with(name(), 'DADOS-BASICOS')]/.."),
    itens_xml(doc, "//PRODUCAO-TECNICA//*[starts-with(name(), 'DADOS-BASICOS')]/..")
  )
  add_id <- function(df) { if (nrow(df)) df$lattes_id <- lid; df }
  out <- list(
    docente = docente,
    nomes_citacao = data.frame(lattes_id = lid, nome = squish(citas)),
    projetos = add_id(projetos_xml(doc)),
    producao = add_id(prod),
    orientacoes = add_id(orientacoes_xml(doc)),
    bancas = add_id(bancas_xml(doc)),
    diagnostico = data.frame()
  )
  validar_esquema(out)
}
