# onms-painel-mobilidade

Dados e indicadores do painel de mobilidade do Observatório Nacional de
Mobilidade Sustentável (ONMS). O painel combina a Pesquisa Nacional de
Mobilidade Urbana (PEMOB) com fontes externas sobre população, renda,
segurança viária e frota de veículos.

Prioridades e status estão em [ROADMAP.md](ROADMAP.md).

## Uso

O projeto usa R 4.5 e `renv`.

```sh
Rscript -e 'renv::restore()'
Rscript scripts/import_pemob.R
Rscript -e 'testthat::test_dir("tests/testthat")'
```

Rode os scripts com locale UTF-8 (`LANG=en_US.UTF-8`).

## Dados do PEMOB

Os arquivos em `data-raw/pemob/` são cópias de um commit fixo do
[data-pemob](https://github.com/inspercidades/data-pemob).
`data-raw/pemob/manifest.csv` registra o caminho de origem, o commit, o
número de linhas e o md5 de cada arquivo. Para atualizar, troque o commit em
`scripts/import_pemob.R` e rode o script de novo. O script procura o
`data-pemob` ao lado deste repositório, ou na pasta indicada em `PEMOB_DIR`.
