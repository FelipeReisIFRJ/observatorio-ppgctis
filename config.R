# Configuração do observatório (R puro). Lido por build.R.
config <- list(
  programa = list(
    nome = "Programa de Pós-Graduação em Ciência, Tecnologia e Inovação em Saúde",
    sigla = "PPGCTIS",
    instituicao = "Instituto Federal do Rio de Janeiro (IFRJ)",
    nivel = "Mestrado Profissional",
    # Regex que reconhece orientações DESTE programa (campo curso do Lattes)
    filtro_curso = "Ci[eê]ncia,? Tecnologia e Inova[cç][aã]o em Sa[uú]de",
    filtro_instituicao = "Instituto Federal de Educa[cç][aã]o, Ci[eê]ncia e Tecnologia do Rio de Janeiro|IFRJ"
  ),
  # Período das abas de produção (anos inclusive). NULL = sem filtro.
  periodo = list(inicio = 2021, fim = 2028),
  # Domínio próprio para o GitHub Pages (ex.: subdomínio do IFRJ). NULL = endereço padrão
  # <usuario>.github.io/<repositorio>. Se preenchido, build.R grava docs/CNAME; o DNS do
  # domínio precisa de um registro CNAME apontando para felipereisifrj.github.io.
  dominio = NULL,
  # CV sem atualização há mais de N dias recebe alerta.
  dias_cv_desatualizado = 180,
  # saida = "docs": o GitHub Pages publica a pasta docs/ do branch main
  pastas = list(curriculos = "data/raw", manual = "data/manual", saida = "docs"),
  # Cores tiradas dos logotipos (verde/preto do PPGCTIS, verde do IFRJ)
  cores = list(primaria = "#1e7a3c", escura = "#0c1a12", secundaria = "#e09f3e", fundo = "#f5f8f6"),
  logos = list(programa = "www/logo_ppgctis.png", instituicao = "www/logo_ifrj.png")
)
