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

Defina `LANG=en_US.UTF-8` e `LC_ALL=en_US.UTF-8` ao rodar os scripts R.

## Dados do PEMOB

O script de importação baixa os arquivos da [pré-release `draft-2026-12-04`][release]
do `data-pemob` e confere cada arquivo com o MD5 fixado em
`scripts/import_pemob.R` antes de gravar. Se uma gravação falhar, a cópia
anterior é restaurada. O [manifesto local](data-raw/pemob/manifest.csv)
registra o nome do arquivo, a tag, o nome do asset na release, o número de
linhas e o MD5. Para atualizar a base, troque a tag e os MD5 em
`scripts/import_pemob.R` e rode o script novamente.

## Revisão de indicadores e exportação para o portal

As [instruções de revisão](review/dashboard/README.md) mostram como gerar os
CSV e a planilha de revisão a partir dos insumos em `data-raw/pemob/`.

Rode `Rscript R/build_pemob_portal.R` para gerar os JSON do painel e os
arquivos TypeScript da tabela do site em `data/portal/v1/`, para 2025 e 2026.
O Git guarda os arquivos TypeScript.

[release]: https://github.com/inspercidades/data-pemob/releases/tag/draft-2026-12-04
