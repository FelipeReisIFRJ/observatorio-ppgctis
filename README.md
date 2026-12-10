# Observatório PPGCTIS (R puro + Lattes)

Site estático no formato do Observatório CTIS, gerado inteiramente em R (`bslib` + `htmltools` + `DT` + `plotly`),
com dados extraídos dos currículos Lattes (PDF ou XML).

## Atualizar o site
1. Coloque os currículos em `data/raw/`: PDF da opção "Imprimir currículo", XML/ZIP exportado, ou PDF/.txt
   da página pública (buscatextual). O formato é detectado pelo conteúdo.
   O nome do arquivo não importa; o Lattes ID é lido do conteúdo. Se houver mais de um arquivo do mesmo docente,
   vale o de atualização mais recente (empate: XML).
2. `Rscript build.R`
3. Abra `docs/index.html` e confira a página **Atualização** (status dos currículos, completude, cobertura).

O procedimento para os docentes imprimirem o PDF sem filtro está na própria página Atualização ("Como atualizar").

## Estrutura
```
build.R                 ponto de entrada (lê, prepara, gera o site)
config.R                programa, período, prazos, pastas, cores
R/utils_texto.R         limpeza de texto, separação autor/título
R/lattes_pdf.R          leitor do PDF "Imprimir currículo" (inclui seções que o template não cobre)
R/lattes_web.R          leitor da página pública (PDF salvo pelo navegador ou .txt copiado)
R/lattes_xml.R          leitor do XML (mesmo esquema; ainda não validado com XML real)
R/lattes_read.R         escolhe o leitor; versão mais recente por docente
R/atualizacao.R         completude: itens listados x "Totais de produção" do CV
R/classificacao.R       seção do Lattes -> aba do site; deduplicação; cobertura
R/preparar_dados.R      tabelas finais + CSVs
R/site_componentes.R    tema bslib, navbar, cards, tabelas
R/site_paginas.R        estrutura do menu e de cada seção
R/site_render.R         gera _site/*.html
data/manual/            CSVs das seções sem fonte no Lattes
tests/testthat/         testes (Rscript -e 'testthat::test_dir("tests/testthat")')
```

## O que não é R
- A saída: HTML, e o CSS/JS do Bootstrap, DataTables e Plotly, empacotados pelos pacotes R em `_site/lib/`.
- Um bloco de CSS dentro de `R/site_componentes.R` (`bs_add_rules`), escrito como string R.
- Os CSVs de `data/manual/` (dados, não código) e este README.

Pacotes: pdftools, xml2, bslib, htmltools, DT, plotly, fontawesome, testthat. Para fixar versões: `renv::init()`.

## Publicar no GitHub Pages
O site é gerado na sua máquina e só o resultado (`docs/`) vai para o GitHub. Os PDFs do Lattes ficam fora
do repositório (`.gitignore`): eles trazem endereço, telefone e data de nascimento dos docentes.

1. Atualize os PDFs em `data/raw/` e rode `Rscript build.R`.
2. Confira `docs/index.html` e a página Atualização.
3. `git add -A && git commit -m "Atualiza dados do Lattes" && git push`
4. Primeira vez: no GitHub, *Settings > Pages > Build and deployment*: *Deploy from a branch*, branch `main`, pasta `/docs`.

### Endereço sem o nome de usuário
Por padrão o endereço é `https://felipereisifrj.github.io/observatorio-ppgctis/`. Para usar um domínio próprio
(ex.: um subdomínio do IFRJ), preencha `dominio` em `config.R`, rode `build.R` (gera `docs/CNAME`) e peça ao
responsável pelo DNS um registro **CNAME** do domínio apontando para `felipereisifrj.github.io`. Depois, em
*Settings > Pages > Custom domain*, informe o mesmo domínio e marque *Enforce HTTPS*.

Os testes que usam PDFs reais são pulados quando os PDFs não estão presentes (ex.: num clone novo).
