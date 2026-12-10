# Gera o observatório a partir dos currículos em data/raw/.
# Uso (na raiz do projeto):  Rscript build.R
options(warn = 1)
source("config.R", encoding = "UTF-8")
for (f in list.files("R", pattern = "\\.R$", full.names = TRUE)) source(f, encoding = "UTF-8")

dados <- preparar_dados(config)
saveRDS(dados, "data/processed/observatorio.rds")
arquivos <- render_site(dados)

st <- dados$status
message(sprintf("Site gerado em %s/ (%d páginas). Docentes: %d | Produções: %d | Orientações: %d | Bancas: %d",
                config$pastas$saida, length(arquivos), nrow(dados$docente), nrow(dados$producao),
                nrow(dados$orientacoes), nrow(dados$bancas)))
alertas <- st[!grepl("^completo", st$status) | st$desatualizado, ]
if (nrow(alertas)) message("ATENÇÃO, currículos com alerta:\n",
  paste(sprintf("  - %s: %s%s", alertas$nome, alertas$status,
                ifelse(alertas$desatualizado, " (CV desatualizado)", "")), collapse = "\n"))
nao_exib <- dados$cobertura[!dados$cobertura$exibido & is.na(dados$cobertura$destino), ]
if (nrow(nao_exib)) message("Seções do Lattes sem lugar no site: ", paste(unique(nao_exib$secao), collapse = "; "))
