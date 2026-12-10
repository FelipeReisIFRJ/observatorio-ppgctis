# Leitor da página pública do Lattes (buscatextual "visualizacv"), salva em
# PDF pelo navegador ou copiada como texto (.txt).
#
# Diferenças em relação à impressão "Imprimir currículo" (R/lattes_pdf.R):
# - o número do item vem sozinho numa linha ("12.") e o texto vem depois;
# - período ("2010 - 2014") e rótulos ("Nome", "Lattes iD") ficam em linhas próprias;
# - não há bloco "Totais de produção", então a completude é conferida pela
#   numeração de cada seção, não pelos totais do CV;
# - no texto copiado (.txt) a ordem das linhas sai embaralhada perto das
#   quebras de página: cabeçalhos aparecem antes ou depois dos primeiros itens.
#   Por isso a seção de cada item é decidida por maioria dentro da sequência
#   numérica (1, 2, 3...) e não só pelo último cabeçalho visto.

# ---- Dicionários de cabeçalhos da página pública ------------------------------

blocos_web <- c(
  "Identificação" = "Identificação", "Endereço" = "Endereço",
  "Formação acadêmica/titulação" = "Formação acadêmica/titulação",
  "Pós-doutorado" = "Pós-doutorado",
  "Formação Complementar" = "Formação complementar",
  "Formação complementar" = "Formação complementar",
  "Atuação Profissional" = "Atuação profissional",
  "Atuação profissional" = "Atuação profissional",
  "Linhas de pesquisa" = "Linhas de pesquisa",
  "Projetos de pesquisa" = "Projetos", "Projetos de extensão" = "Projetos",
  "Projetos de desenvolvimento" = "Projetos", "Projetos de ensino" = "Projetos",
  "Outros projetos" = "Projetos", "Outros Projetos" = "Projetos",
  "Membro de corpo editorial" = "Membro de corpo editorial",
  "Membro de comitê de assessoramento" = "Membro de comitê de assessoramento",
  "Revisor de periódico" = "Revisor de periódico",
  "Revisor de projeto de fomento" = "Revisor de projeto de fomento",
  "Áreas de atuação" = "Áreas de atuação", "Idiomas" = "Idiomas",
  "Prêmios e títulos" = "Prêmios e títulos",
  "Produções" = "Produção", "Inovação" = "Inovação",
  "Educação e Popularização de C & T" = "Educação e Popularização de C&T",
  "Educação e Popularização de C&T" = "Educação e Popularização de C&T",
  "Orientações" = "Orientações e Supervisões",
  "Bancas" = "Bancas", "Eventos" = "Eventos",
  "Outras informações relevantes" = "Outras informações relevantes"
)

grupos_web <- c(
  "Produção bibliográfica" = "Produção bibliográfica",
  "Produção técnica" = "Produção técnica",
  "Produção artística/cultural" = "Produção artística/cultural",
  "Orientações e supervisões em andamento" = "Orientações e supervisões em andamento",
  "Orientações e supervisões concluídas" = "Orientações e supervisões concluídas",
  "Participação em bancas de trabalhos de conclusão" = "Participação em banca de trabalhos de conclusão",
  "Participação em bancas de comissões julgadoras" = "Participação em banca de comissões julgadoras"
)

secoes_web <- list(
  producao = c(
    "Citações", "Artigos completos publicados em periódicos", "Artigos aceitos para publicação",
    "Livros publicados/organizados ou edições", "Capítulos de livros publicados",
    "Textos em jornais de notícias/revistas",
    "Trabalhos completos publicados em anais de congressos",
    "Resumos expandidos publicados em anais de congressos",
    "Resumos publicados em anais de congressos", "Resumos publicados em anais de congressos (artigos)",
    "Apresentações de Trabalho",
    "Outras produções bibliográficas", "Partitura musical", "Tradução", "Prefácio, posfácio",
    "Assessoria e consultoria", "Programas de computador sem registro",
    "Programa de computador sem registro", "Programa de computador registrado",
    "Programa de computador", "Patentes e registros", "Patente", "Marca", "Desenho industrial",
    "Produtos tecnológicos", "Processos ou técnicas", "Trabalhos técnicos",
    "Demais tipos de produção técnica", "Cursos de curta duração ministrados",
    "Desenvolvimento de material didático ou instrucional",
    "Entrevistas, mesas redondas, programas e comentários na mídia",
    "Redes sociais, websites e blogs", "Editoração", "Relatório de pesquisa",
    "Cartas, mapas ou similares", "Maquete", "Programa de Rádio ou TV",
    "Outras produções artísticas/culturais", "Artes Cênicas", "Música", "Artes Visuais",
    "Projeto de desenvolvimento tecnológico", "Projeto de extensão", "Projeto de ensino",
    "Projeto de pesquisa", "Outros tipos de produção técnica", "Livros e capítulos",
    "Produto tecnológico", "Programa de Computador sem registro de patente",
    "Programa de Computador registrado", "Organização de eventos, congressos, exposições e feiras"
  ),
  orientacoes = c(
    "Dissertação de mestrado", "Tese de doutorado", "Supervisão de pós-doutorado",
    "Monografia de conclusão de curso de aperfeiçoamento/especialização",
    "Monografias de conclusão de curso de aperfeiçoamento/especialização",
    "Trabalho de conclusão de curso de graduação", "Iniciação científica",
    "Orientações de outra natureza"
  ),
  bancas = c(
    "Mestrado", "Doutorado", "Teses de doutorado", "Qualificações de Doutorado",
    "Qualificações de Mestrado", "Exame de qualificação de mestrado",
    "Exame de qualificação de doutorado", "Trabalhos de conclusão de curso de graduação",
    "Graduação", "Monografias de cursos de aperfeiçoamento/especialização",
    "Aperfeiçoamento/Especialização", "Professor titular", "Concurso público",
    "Livre docência", "Avaliação de cursos", "Outras participações"
  ),
  eventos = c(
    "Participação em eventos, congressos, exposições e feiras",
    "Organização de eventos, congressos, exposições e feiras"
  )
)

# Linhas que não são conteúdo (controles da página).
linhas_ruido_web <- c("Ordenar por", "Ordem Cronológica", "Ordem cronológica",
                      "Ordem de importância", "Imprimir currículo")

# ---- Leitura ------------------------------------------------------------------

#' Lê as linhas (aparadas, sem vazias) de um PDF ou TXT da página pública.
ler_linhas_web <- function(path) {
  ext <- tolower(tools::file_ext(path))
  linhas <- if (ext == "pdf") {
    unlist(strsplit(pdftools::pdf_text(path), "\n", fixed = TRUE), use.names = FALSE)
  } else {
    readLines(path, encoding = "UTF-8", warn = FALSE)
  }
  linhas <- enc2utf8(gsub("[\r\f]", "", linhas))
  linhas <- squish(linhas)
  linhas <- linhas[nzchar(linhas)]
  fim <- grep("^Página gerada pelo Sistema Currículo Lattes", linhas)[1]
  if (!is.na(fim)) linhas <- linhas[seq_len(fim - 1)]
  linhas[nzchar(linhas) & !linhas %in% linhas_ruido_web]
}

#' TRUE se o PDF é a página pública (número do item sozinho na linha).
eh_formato_web <- function(path) {
  ext <- tolower(tools::file_ext(path))
  if (ext == "txt") return(TRUE)
  l <- unlist(strsplit(pdftools::pdf_text(path), "\n", fixed = TRUE))
  sozinho <- sum(grepl("^\\s*\\d{1,3}\\.\\s*$", l))
  com_texto <- sum(grepl("^\\s*\\d{1,3}\\.\\s{2,}\\S", l))
  sozinho > com_texto
}

# ---- Estrutura ----------------------------------------------------------------

#' Estado (bloco/grupo/seção) linha a linha, só pelos cabeçalhos.
estado_web <- function(tx) {
  n <- length(tx)
  bloco <- grupo <- secao <- character(n)
  cab <- logical(n)
  b <- g <- s <- ""
  for (i in seq_len(n)) {
    t <- tx[i]
    dic_secao <- switch(b,
      "Produção" = , "Inovação" = , "Educação e Popularização de C&T" = secoes_web$producao,
      "Orientações e Supervisões" = secoes_web$orientacoes,
      "Bancas" = secoes_web$bancas, "Eventos" = secoes_web$eventos, character())
    projeto_inovacao <- b == "Inovação" && grepl("^Projetos? de ", t)
    if (t %in% names(blocos_web) && !projeto_inovacao &&
        !(t == "Endereço" && b != "Identificação" && nzchar(b))) {
      novo <- blocos_web[[t]]
      if (novo != b) { b <- novo; g <- ""; s <- "" }
      cab[i] <- TRUE
    } else if (t %in% names(grupos_web)) {
      g <- grupos_web[[t]]; s <- ""; cab[i] <- TRUE
    } else if (t %in% dic_secao || projeto_inovacao) {
      s <- t; cab[i] <- TRUE
    }
    bloco[i] <- b; grupo[i] <- g; secao[i] <- s
  }
  data.frame(texto = tx, bloco = bloco, grupo = grupo, secao = secao,
             cabecalho = cab, stringsAsFactors = FALSE)
}

#' Itens numerados: um "N." só abre item se N == 1 ou N == anterior + 1
#' (um "67." solto é quebra de "p. 66-67." e fica no texto). A seção de cada
#' sequência 1..n é a mais frequente entre as linhas dos seus números.
itens_web <- function(est) {
  num_linha <- suppressWarnings(as.integer(sub("^(\\d{1,3})\\.$", "\\1", est$texto)))
  num_linha[!grepl("^\\d{1,3}\\.$", est$texto)] <- NA
  blocos_num <- c("Produção", "Inovação", "Educação e Popularização de C&T",
                  "Orientações e Supervisões", "Bancas", "Eventos")
  inicio <- rep(FALSE, nrow(est)); seq_id <- rep(NA_integer_, nrow(est))
  ant <- 0L; sid <- 0L; saltos <- 0L
  pos <- which(!is.na(num_linha))
  for (j in seq_along(pos)) {
    i <- pos[j]
    k <- num_linha[i]
    # no texto copiado, "101." pode sair partido em "10" + "1."
    if (i > 1 && grepl("^\\d{1,2}$", est$texto[i - 1])) {
      k2 <- as.integer(paste0(est$texto[i - 1], k))
      if (k2 == ant + 1L && k2 > 99L) { k <- k2; num_linha[i] <- k2; est$cabecalho[i - 1] <- TRUE }
    }
    # "v.\n1." no meio de uma referência: o número seguinte continua a sequência atual
    prox <- if (j < length(pos)) num_linha[pos[j + 1]] else NA
    sem_cabecalho <- j > 1 && !any(est$cabecalho[pos[j - 1]:i])
    if (k == 1L && ant > 0L && sem_cabecalho && identical(prox, ant + 1L)) next
    if (k == 1L) { sid <- sid + 1L; ant <- 1L; inicio[i] <- TRUE; seq_id[i] <- sid }
    else if (k == ant + 1L) { ant <- k; inicio[i] <- TRUE; seq_id[i] <- sid }
    # salto curto (ex.: 10 -> 12) sugere item perdido; números distantes são
    # pedaços de paginação ("p. 44-\n45.") e não contam
    else if (k > ant + 1L && k <= ant + 3L && est$bloco[i] %in% blocos_num) saltos <- saltos + 1L
  }
  orfaos <- saltos
  ini <- which(inicio)
  if (!length(ini)) return(list(itens = data.frame(), orfaos = orfaos))
  fim <- c(ini[-1] - 1L, nrow(est))
  itens <- do.call(rbind, Map(function(a, z) {
    corpo <- if (z > a) (a + 1):z else integer()
    corpo <- corpo[!est$cabecalho[corpo]]
    data.frame(seq = seq_id[a], numero = num_linha[a], linha = a,
               bloco = est$bloco[a], grupo = est$grupo[a], secao = est$secao[a],
               texto = juntar_linhas(est$texto[corpo]), stringsAsFactors = FALSE)
  }, ini, fim))
  # maioria por sequência (ignora estados sem seção quando houver outro)
  chave <- paste(itens$bloco, itens$grupo, itens$secao, sep = "\u001f")
  for (s in unique(itens$seq)) {
    ix <- which(itens$seq == s)
    cand <- chave[ix]
    com_secao <- cand[nzchar(itens$secao[ix])]
    if (length(com_secao)) cand <- com_secao
    vence <- names(sort(table(cand), decreasing = TRUE))[1]
    p <- strsplit(vence, "\u001f", fixed = TRUE)[[1]]
    p <- c(p, "", "")[1:3]
    itens$bloco[ix] <- p[1]; itens$grupo[ix] <- p[2]; itens$secao[ix] <- p[3]
  }
  itens <- alinhar_secoes(itens, est, blocos_num)
  list(itens = itens[itens$bloco %in% blocos_num | itens$bloco %in% c("Linhas de pesquisa", "Áreas de atuação"), ],
       orfaos = orfaos)
}

#' Casa sequências numeradas e cabeçalhos de seção na ordem do documento.
#' Cada seção com itens tem exatamente um cabeçalho e os dois aparecem na
#' mesma ordem, mesmo quando o texto copiado desloca o cabeçalho para depois
#' dos itens. Programação dinâmica: casar custa a distância (em linhas) entre
#' o cabeçalho e a sequência; pular um cabeçalho (ex.: "Patentes e registros",
#' que só agrupa) ou uma sequência (fica com o rótulo da maioria) custa fixo.
alinhar_secoes <- function(itens, est, blocos_num, custo_pulo = 60) {
  runs <- do.call(rbind, lapply(split(seq_len(nrow(itens)), itens$seq), function(ix)
    data.frame(seq = itens$seq[ix[1]], l1 = min(itens$linha[ix]), lz = max(itens$linha[ix]),
               bloco = itens$bloco[ix[1]])))
  runs <- runs[runs$bloco %in% blocos_num, ]
  h <- which(est$cabecalho & nzchar(est$secao) & est$bloco %in% blocos_num &
               est$texto == est$secao & est$secao != "Citações")
  nr <- nrow(runs); nh <- length(h)
  if (!nr || !nh) return(itens)
  custo <- function(r, k) {
    if (est$bloco[h[k]] != runs$bloco[r]) return(Inf)
    hl <- h[k]
    if (hl >= runs$l1[r] - 40 && hl <= runs$lz[r]) 0 else min(abs(hl - runs$l1[r]), abs(hl - runs$lz[r]))
  }
  D <- matrix(Inf, nr + 1, nh + 1); D[1, ] <- (0:nh) * custo_pulo; D[, 1] <- (0:nr) * custo_pulo
  for (r in seq_len(nr)) for (k in seq_len(nh)) {
    D[r + 1, k + 1] <- min(D[r, k] + custo(r, k), D[r, k + 1] + custo_pulo, D[r + 1, k] + custo_pulo)
  }
  r <- nr; k <- nh
  while (r > 0 && k > 0) {
    if (is.finite(D[r, k]) && D[r + 1, k + 1] == D[r, k] + custo(r, k)) {
      ix <- itens$seq == runs$seq[r]
      itens$grupo[ix] <- est$grupo[h[k]]; itens$secao[ix] <- est$secao[h[k]]
      r <- r - 1; k <- k - 1
    } else if (D[r + 1, k + 1] == D[r, k + 1] + custo_pulo) r <- r - 1 else k <- k - 1
  }
  itens
}

#' Converte as linhas da página pública para o formato que os parsers de
#' blocos não numerados de R/lattes_pdf.R esperam: "AAAA - AAAA   texto",
#' "N.  texto" e o vínculo "AAAA - Atual   Vínculo: ...".
seg_compativel_web <- function(est) {
  tx <- est$texto
  rx_per <- "^(\\d{4})\\s*-\\s*(\\d{4}|Atual)$|^(\\d{4})$"
  rx_num <- "^\\d{1,3}\\.$"
  juntar <- which((grepl(rx_per, tx) | grepl(rx_num, tx)) & !est$cabecalho)
  juntar <- juntar[juntar < length(tx)]
  juntar <- juntar[!est$cabecalho[juntar + 1] & !grepl(rx_per, tx[juntar + 1])]
  tx[juntar] <- paste0(tx[juntar], "   ", tx[juntar + 1])
  manter <- setdiff(seq_along(tx), juntar + 1)
  # "Vínculo institucional" é rótulo: a linha seguinte já traz o período
  seg <- est[manter, ]
  seg$texto <- tx[manter]
  seg <- seg[seg$texto != "Vínculo institucional", ]
  data.frame(linha = seq_len(nrow(seg)), indent = 0L, texto = seg$texto,
             bloco = seg$bloco, grupo = seg$grupo, secao = seg$secao, stringsAsFactors = FALSE)
}

parse_identificacao_web <- function(tx) {
  rotulo_seguinte <- function(rotulo) {
    i <- which(tx == rotulo)[1]
    if (is.na(i) || i == length(tx)) NA_character_ else tx[i + 1]
  }
  nome <- rotulo_seguinte("Nome")
  if (is.na(nome)) nome <- tx[1]
  id <- sub(".*lattes\\.cnpq\\.br/(\\d{16}).*", "\\1", grep("lattes\\.cnpq\\.br/\\d{16}", tx, value = TRUE)[1])
  atu <- sub(".*em (\\d{2}/\\d{2}/\\d{4}).*", "\\1", grep("Última atualização do currículo em", tx, value = TRUE)[1])
  # resumo: depois da linha de atualização até "(Texto informado pelo autor)"
  i0 <- grep("Última atualização do currículo em", tx)[1]
  i1 <- grep("\\(Texto (informado|gerado)", tx)
  i1 <- i1[!is.na(i0) & i1 > i0][1]
  resumo <- if (!is.na(i1)) juntar_linhas(tx[(i0 + 1):i1]) else NA_character_
  resumo <- squish(sub("\\(Texto (informado pelo autor|gerado automaticamente.*)\\)", "", resumo))
  # nomes em citações: entre "Nome em citações" e "Lattes iD"/"Orcid iD"
  j <- grep("^Nome em citações", tx)[1]
  citas <- character()
  if (!is.na(j)) {
    k <- grep("^(Lattes iD|Orcid iD|País de)", tx)
    k <- k[k > j][1]
    bloco <- tx[(j + 1):(k - 1)]
    bloco <- bloco[bloco != "bibliográficas"]
    citas <- squish(strsplit(paste(bloco, collapse = ""), ";", fixed = TRUE)[[1]])
    citas <- citas[nchar(citas) > 3 & !grepl("^\\d+$", citas)]
  }
  list(
    docente = data.frame(lattes_id = id, nome = nome, atualizacao = as.Date(atu, "%d/%m/%Y"),
                         resumo = resumo, stringsAsFactors = FALSE),
    nomes_citacao = unique(citas)
  )
}

# Na página pública o papel vem no texto ("Coorientador: Fulano"); a seção
# recebe o sufixo usado pela impressão ("...: co-orientador") para o
# classificador e o site tratarem os dois formatos igual.
papel_orientacao_web <- function(secao, texto) {
  co <- grepl("Co-?orientador(:|\\))", texto, ignore.case = TRUE)
  ifelse(co, paste0(secao, ": co-orientador"), secao)
}

# O tipo declarado no próprio item vale mais que o cabeçalho (que no .txt
# copiado pode estar deslocado). Sem tipo reconhecível, mantém a seção.
secao_por_texto <- function(secao, texto, regras) {
  for (rx in names(regras)) {
    hit <- grepl(rx, texto, perl = TRUE)
    secao[hit] <- regras[[rx]]
    texto[hit] <- ""   # primeira regra que casar vence
  }
  secao
}

regras_orientacao_web <- c(
  "Disserta[cç][aã]o \\(Mestrado" = "Dissertação de mestrado",
  "Tese \\(Doutorado" = "Tese de doutorado",
  "Supervis[aã]o de p[oó]s-doutorado" = "Supervisão de pós-doutorado",
  "Trabalho de Conclus[aã]o de Curso\\.? \\(Gradua" = "Trabalho de conclusão de curso de graduação",
  "Inicia[cç][aã]o Cient[ií]fica\\.? \\(" = "Iniciação científica",
  "Monografia\\.? \\((Aperfei|Especializa)" = "Monografia de conclusão de curso de aperfeiçoamento/especialização",
  "Orienta[cç][aã]o de outra natureza" = "Orientações de outra natureza"
)

regras_banca_web <- c(
  "Exame de qualifica[cç][aã]o \\(Mestrando" = "Exame de qualificação de mestrado",
  "Exame de qualifica[cç][aã]o \\(Doutorando" = "Exame de qualificação de doutorado",
  "Disserta[cç][aã]o \\(Mestrado" = "Mestrado",
  "Tese \\(Doutorado" = "Doutorado",
  "Trabalho de Conclus[aã]o de Curso\\.? \\(Gradua" = "Graduação",
  "Monografia\\.? \\((Aperfei|Especializa)" = "Aperfeiçoamento/Especialização"
)

# Nomes da página pública -> nomes da impressão, para o site agrupar igual.
nomes_banca_web <- c(
  "Teses de doutorado" = "Doutorado", "Qualificações de Mestrado" = "Exame de qualificação de mestrado",
  "Qualificações de Doutorado" = "Exame de qualificação de doutorado",
  "Trabalhos de conclusão de curso de graduação" = "Graduação",
  "Monografias de cursos de aperfeiçoamento/especialização" = "Aperfeiçoamento/Especialização"
)

# ---- Função principal ----------------------------------------------------------

#' Lê a página pública do Lattes (PDF salvo pelo navegador ou .txt).
ler_lattes_web <- function(path) {
  tx <- ler_linhas_web(path)
  ident <- parse_identificacao_web(tx)
  lid <- ident$docente$lattes_id
  if (is.na(lid)) stop("Lattes ID não encontrado: o arquivo é um currículo Lattes?")
  est <- estado_web(tx)
  r <- itens_web(est)
  itens <- r$itens
  if (!nrow(itens)) stop("Nenhum item numerado encontrado.")
  seg <- seg_compativel_web(est)

  # Diagnóstico: com números consecutivos garantidos, a perda aparece como
  # número "órfão" (fora de sequência) ou seção vazia.
  chave <- gsub(" >  > ", " > ", paste(itens$bloco, itens$grupo, itens$secao, sep = " > "))
  diag <- do.call(rbind, lapply(split(itens$numero, chave), function(v)
    data.frame(esperado = max(v), extraido = length(v))))
  diag$secao <- rownames(diag); rownames(diag) <- NULL

  is_prod <- itens$bloco %in% c("Produção", "Inovação", "Educação e Popularização de C&T") |
    (itens$bloco == "Eventos" & grepl("Organização", itens$secao))
  is_ori <- itens$bloco == "Orientações e Supervisões"
  is_ban <- itens$bloco == "Bancas"
  is_evt <- itens$bloco == "Eventos" & !grepl("Organização", itens$secao)
  base <- c("bloco", "grupo", "secao", "numero", "texto")

  cbind_safe <- function(a, b) if (nrow(a)) cbind(a, b) else a
  prod <- itens[is_prod & itens$secao != "Citações", base]
  prod <- cbind_safe(prod, do.call(rbind, lapply(prod$texto, parse_referencia, ident$nomes_citacao)))
  ori <- itens[is_ori, base]
  if (nrow(ori)) {
    ori$secao <- papel_orientacao_web(secao_por_texto(ori$secao, ori$texto, regras_orientacao_web), ori$texto)
    limpo <- sub("\\.?\\s*(Co-?)?[Oo]rientador:.*$", ".", ori$texto)
    limpo <- sub("\\.?\\s*\\((Co-?)?[Oo]rientador\\)\\.?\\s*$", ".", limpo)
    ori <- cbind(ori, do.call(rbind, lapply(limpo, parse_orientacao)))
    ori$titulo <- squish(sub("\\.?\\s*In[ií]cio:\\s*$", "", ori$titulo))
  }
  ban <- itens[is_ban, base]
  if (nrow(ban)) {
    trab <- !grepl("comissões julgadoras", ban$grupo)
    ren <- ban$secao %in% names(nomes_banca_web)
    ban$secao[ren] <- nomes_banca_web[ban$secao[ren]]
    ban$secao[trab] <- secao_por_texto(ban$secao[trab], ban$texto[trab], regras_banca_web)
  }
  ban <- cbind_safe(ban, do.call(rbind, lapply(ban$texto, parse_banca)))
  evt <- itens[is_evt, base]
  if (nrow(evt)) evt$ano <- extrair_ano(evt$texto)

  add_id <- function(df) { if (!is.null(df) && nrow(df)) df$lattes_id <- lid; df }
  out <- list(
    docente = transform(ident$docente, fonte = "web", arquivo = basename(path)),
    nomes_citacao = data.frame(lattes_id = lid, nome = ident$nomes_citacao),
    formacao = add_id(parse_formacao(seg)),
    premios = add_id(parse_premios(seg)),
    linhas_pesquisa = add_id(parse_linhas_pesquisa(seg)),
    projetos = add_id(parse_projetos(seg)),
    producao = add_id(prod),
    orientacoes = add_id(ori),
    bancas = add_id(ban),
    eventos = add_id(evt),
    totais = data.frame(),
    citacoes = add_id(parse_citacoes(tx)),
    revisor_periodico = add_id(parse_vinculo_periodico(seg, "Revisor de periódico")),
    corpo_editorial = add_id(parse_vinculo_periodico(seg, "Membro de corpo editorial")),
    comite_assessoramento = add_id(parse_vinculo_fomento(seg, "Membro de comitê de assessoramento")),
    revisor_fomento = add_id(parse_vinculo_fomento(seg, "Revisor de projeto de fomento")),
    areas_atuacao = add_id(parse_areas_atuacao(seg)),
    idiomas = add_id(parse_idiomas(seg)),
    formacao_complementar = add_id(parse_formacao_complementar(seg)),
    atuacao = add_id(parse_atuacao(seg)),
    outras_informacoes = add_id(parse_outras_informacoes(seg)),
    cobertura = add_id(cobertura_secoes(seg, itens)),
    diagnostico = add_id(transform(diag, orfaos = r$orfaos))
  )
  validar_esquema(out)
}
