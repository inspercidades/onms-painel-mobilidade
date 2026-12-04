# Planilha de revisão de indicadores do PEMOB

A planilha `pemob_indicator_review.xlsx` reúne os questionários municipais
e metropolitanos em abas separadas. Também contém diagnósticos, resumos de
participação, respostas por edição e um glossário. A revisão inclui
perguntas com pelo menos duas respostas válidas.

Marque `sim` ou `não` em `Tabela?` e `Dashboard?` para decidir onde exibir
cada indicador. Ao refazer a planilha, o script preserva as decisões e as
notas por nível do questionário e código da pergunta. Se uma pergunta com
decisão ou nota desaparecer, o script interrompe a geração.

## Gerar a planilha

Na raiz do repositório, use as dependências do `renv.lock` e instale
`openpyxl` e `lxml` no ambiente Python. Importe os dados antes de gerar
os CSV e a planilha.

```sh
export LANG=en_US.UTF-8 LC_ALL=en_US.UTF-8
Rscript scripts/import_pemob.R
Rscript review/dashboard/build_indicator_review.R
python3 review/dashboard/format_indicator_review.py
```

Defina `PEMOB_REVIEW_OUTPUT_DIR` para gravar os CSV em outra pasta. O
formatador lê os CSV de `review/dashboard/` e só substitui a planilha após
concluir a gravação do novo arquivo.

## Insumos

- `data-raw/pemob/{municipal,metropolitan}_long.csv` fornece as respostas de
  cada edição. O script conta respostas de participantes cujo
  `parse_status` difere de `missing` e exclui imputações.
- `data-raw/pemob/codebook.csv` fornece as redações por edição.
  `pemob_questions.csv` e `dict_portal_pemob.csv` fornecem rótulos e
  categorias. O script mantém separados os códigos de cada questionário.
- `site_labels_snapshot.csv` e `site_live_by_year.csv` registram os
  rótulos, as opções do menu e a presença de valores no site de 2019 a
  2024, no commit `28d2cd8` do [repositório do Observatório][site].
  Os SHA-256 são
  `e60dddeba6506530e15a88cb5a47c3d35648ee9a8fdb8f16725c407ddaeec27d`
  e `9cbf93958f3447a0f663c3949385e286f6e8376f9b2b24688a1d7c7ce8be4d34`,
  respectivamente.
- A série metropolitana começa em 2019 e pula 2020. Os campos de presença
  no site e os diagnósticos exclusivos de variáveis numéricas ficam em
  branco na revisão metropolitana.

## Testes

```sh
LANG=en_US.UTF-8 LC_ALL=en_US.UTF-8 Rscript -e 'testthat::test_dir("tests/testthat")'
python3 -m unittest discover -s tests -p 'test_indicator_review_formatter.py'
```

[site]: https://github.com/inspercidades/observatorio/tree/28d2cd8efae2061b01ab58cf785f8fa1e2cfb66f
