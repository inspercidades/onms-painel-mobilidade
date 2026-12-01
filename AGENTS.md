# Instruções para agentes

- Leia `ROADMAP.md` antes de propor trabalho. Ele guarda as decisões e a
  ordem das fases.
- Documentação, registros e textos do painel ficam em português. Código,
  nomes de funções e colunas ficam em inglês.
- `data-raw/pemob/` só muda por `scripts/import_pemob.R`. Nunca edite esses
  arquivos à mão.
- Variáveis e indicadores entram no painel só com aprovação registrada no
  roadmap. A regra é qualidade antes de cobertura.
- Escreva os testes antes da implementação e rode
  `Rscript -e 'testthat::test_dir("tests/testthat")'` com
  `LANG=en_US.UTF-8`.
- Siga o estilo tidyverse, use o pipe nativo `|>`, `cli` para mensagens e
  `here::here()` para caminhos. Formate o código R com AIR.
- Cores de gráficos seguem as paletas de dados do manual do ONMS
  (`marca-onms`) ou o insperplot.
