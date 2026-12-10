raiz <- normalizePath(file.path(testthat::test_path(), "..", ".."))
source(file.path(raiz, "config.R"), encoding = "UTF-8")
for (f in list.files(file.path(raiz, "R"), pattern = "\\.R$", full.names = TRUE)) source(f, encoding = "UTF-8")
pdf <- file.path(raiz, "tests/testthat/fixtures/lattes_filtrado.pdf")

test_that("PDF filtrado é detectado pelos Totais do próprio CV", {
  skip_if_not(file.exists(pdf))
  x <- ler_lattes_pdf(pdf)
  c <- verificar_completude(x)
  art <- c[c$indicador == "Artigos em periódicos", ]
  expect_equal(art$listados, 86); expect_equal(art$total_cv, 137); expect_false(art$ok)
  st <- status_curriculos(x, periodo_inicio = 2021, dias_desatualizado = 180)
  expect_equal(st$status, "filtrado, cobre o período")
  st <- status_curriculos(x, periodo_inicio = 2017, dias_desatualizado = 180)
  expect_equal(st$status, "incompleto para o período")
})

test_that("seções extras do Lattes são extraídas", {
  skip_if_not(file.exists(pdf))
  x <- ler_lattes_pdf(pdf)
  expect_equal(nrow(x$revisor_periodico), 11)
  expect_equal(nrow(x$corpo_editorial), 2)
  expect_equal(nrow(x$idiomas), 5)
  expect_gt(nrow(x$atuacao), 10)
  expect_equal(nrow(x$outras_informacoes), 3)
})

completo <- file.path(raiz, "data/raw/2170163206535560.pdf")

test_that("PDF completo bate com os Totais em todos os indicadores", {
  skip_if_not(file.exists(completo))
  x <- ler_lattes_pdf(completo)
  c <- verificar_completude(x)
  expect_true(all(c$listados == c$total_cv), info = paste(capture.output(print(c)), collapse = "\n"))
  expect_equal(status_curriculos(x, 2021, 1e6)$status, "completo")
  expect_equal(sum(x$diagnostico$esperado - x$diagnostico$extraido), 0)
})

test_that("mesmo docente e mesma data: vence o PDF mais completo; nome do arquivo não importa", {
  skip_if_not(file.exists(pdf) && file.exists(completo))
  d <- tempfile(); dir.create(d)
  file.copy(pdf, file.path(d, "a_filtrado.pdf")); file.copy(completo, file.path(d, "z_completo.pdf"))
  x <- ler_pasta_lattes(d)
  expect_equal(nrow(x$docente), 1)
  expect_equal(x$arquivos$arquivo[x$arquivos$usado], "z_completo.pdf")
})

test_that("toda seção do PDF de exemplo tem lugar no site", {
  skip_if_not(file.exists(pdf))
  x <- ler_lattes_pdf(pdf)
  cob <- anotar_cobertura(x$cobertura)
  expect_true(all(!is.na(cob$destino)), info = paste(cob$secao[is.na(cob$destino)], collapse = "; "))
})
