# Leitor da página pública (PDF salvo pelo navegador ou .txt copiado).
# Texto sintético: nenhum dado real de docente no repositório.

texto_web <- function() c(
  "Fulana de Tal",
  "Endereço para acessar este CV: http://lattes.cnpq.br/1234567890123456",
  "ID Lattes: 1234567890123456",
  "Última atualização do currículo em 01/10/2026",
  "Professora do IFRJ. (Texto informado pelo autor)",
  "Identificação", "Nome", "Fulana de Tal", "Nome em citações", "bibliográficas",
  "TAL, F.;TAL, FULANA", "Lattes iD", "http://lattes.cnpq.br/1234567890123456",
  "Produções", "Produção bibliográfica",
  # item 1 antes do cabeçalho (deslocamento do texto copiado)
  "1.", "TAL, F. ; SILVA, A. . Artigo um. Revista A, v.", "1.",   # "v.\n1." não abre item
  "Artigos completos publicados em periódicos", "Ordenar por", "Ordem Cronológica",
  "2.", "TAL, F. . Artigo dois. Revista B, v. 2, p. 1-10, 2024.",
  "1.", "TAL, F. . Capítulo um. In: Org. (Org.). Livro. 1ed. Rio: Ed, 2023, v. 1, p. 1-9.",
  "2.", "TAL, F. . Capítulo dois. In: Org. (Org.). Livro. 1ed. Rio: Ed, 2022, v. 1, p. 1-9.",
  # cabeçalho só depois dos itens
  "Capítulos de livros publicados",
  "Orientações", "Orientações e supervisões em andamento", "Dissertação de mestrado",
  "1.", "Aluno Um. Título da dissertação. Início: 2025. Dissertação (Mestrado profissional em Ciência, Tecnologia e Inovação em Saúde) - Instituto Federal de Educação, Ciência e Tecnologia do Rio de Janeiro. (Orientador).",
  "2.", "Aluno Dois. Título do TCC. Início: 2025. Trabalho de Conclusão de Curso (Graduação em Fisioterapia) - Instituto Federal de Educação, Ciência e Tecnologia do Rio de Janeiro. (Orientador).",
  "Página gerada pelo Sistema Currículo Lattes em 01/12/2026"
)

test_that("página pública: identificação, alinhamento de seções e tipo pelo texto", {
  f <- tempfile(fileext = ".txt"); writeLines(texto_web(), f, useBytes = TRUE)
  cv <- ler_lattes(f)
  expect_equal(cv$docente$lattes_id, "1234567890123456")
  expect_equal(cv$docente$nome, "Fulana de Tal")
  expect_equal(cv$docente$fonte, "web")
  expect_equal(cv$docente$atualizacao, as.Date("2026-10-01"))
  expect_true("TAL, F." %in% cv$nomes_citacao$nome)
  p <- cv$producao
  expect_equal(nrow(p), 4)
  expect_equal(sum(p$secao == "Artigos completos publicados em periódicos"), 2)
  expect_equal(sum(p$secao == "Capítulos de livros publicados"), 2)
  o <- cv$orientacoes
  expect_equal(nrow(o), 2)
  # o 2º item está sob "Dissertação de mestrado", mas o texto diz TCC
  expect_equal(classificar_orientacao(o$secao)$nivel, c("mestrado", "tcc"))
  expect_false(any(grepl("Início", o$titulo)))
  expect_equal(nrow(cv$totais), 0)
})

test_that("número de 3 dígitos partido no texto copiado ('10' + '0.')", {
  linhas <- c(paste0(1:99, ".")) |> lapply(function(n) c(n, paste("TAL, F. . Resumo", n, ". In: Evento, 2024, Rio. Anais, 2024."))) |> unlist()
  linhas <- c("Produções", "Produção bibliográfica", "Resumos publicados em anais de congressos", linhas,
              "10", "0.", "TAL, F. . Resumo 100. In: Evento, 2024, Rio. Anais, 2024.")
  est <- estado_web(linhas)
  it <- itens_web(est)$itens
  expect_equal(max(it$numero), 100L)
  expect_equal(nrow(it), 100L)
})
