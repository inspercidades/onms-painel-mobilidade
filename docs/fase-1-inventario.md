# Fase 1. Inventário de variáveis candidatas

Este documento resume o inventário para a revisão da fase 1. A evidência de
cada candidata está em [fase-1-evidencia.md](fase-1-evidencia.md), gerado a
partir de `registry/candidates_pemob_evidence.csv`. Os dois scripts abaixo
refazem os arquivos com os dados do PEMOB copiados do commit `95d630c` do
`data-pemob`. As fontes externas candidatas estão em
`registry/candidates_external.csv`.

```sh
Rscript scripts/build_candidate_inventory.R
Rscript scripts/write_inventory_tables.R
```

## Leitura geral

Transporte coletivo concentra quase todas as candidatas fortes. Mobilidade a
pé e segurança viária dependem de fontes externas (DATASUS e Censo 2022),
porque o PEMOB tem poucas perguntas sobre os dois temas. Logística urbana não
tem variável quantitativa no PEMOB. As candidatas são duas marcações do plano
de mobilidade, a inspeção veicular de caminhões (3% dos municípios em 2026) e a
frota de caminhões da SENATRAN.

| Tema | Candidatas fortes | Candidatas a examinar | Candidatas fracas |
|---|---|---|---|
| Transporte coletivo | Tarifa, pontos de embarque e abrigos, velocidade em tráfego misto, frota de ônibus convencionais, idade média da frota, ônibus com plataforma elevatória, viagens no horário | Passageiros, quilômetros percorridos, faixas e corredores exclusivos, velocidade em faixas, viagens incompletas, informação em tempo real, estações e extensão dos trilhos | Receita e subsídios, BRT, articulados, piso baixo, ônibus elétricos |
| A pé | — | Vias exclusivas de pedestres | Calçadas, vias temporárias |
| Bicicleta | Ciclovias e ciclofaixas, depois da revisão dos candidatos a erro | Bicicletas compartilhadas | — |
| Logística urbana | — | Plano de mobilidade trata de carga | Inspeção de caminhões |
| Segurança viária | Agentes de trânsito | Equipamentos de fiscalização, Zona 30, moderação de tráfego | Arrecadação com multas |
| Transversal | Plano de mobilidade, conselho, fundo | Ano do plano | — |

As participações modais da pesquisa origem-destino (4.7.1.G a 4.7.1.I) não
entram na tabela. Cada município informa a pesquisa mais recente, de anos
diferentes, então o valor descreve a cidade, mas não forma uma série anual.

## Problemas encontrados

1. **Valores de 2025 em formato americano.** O arquivo de 2025 grava números
   como `4,983,766.73`. O parser do `data-pemob` manda esses valores para
   revisão, e 204 células de 2025 ficam sem valor. Os mais afetados são
   multas (9.1.4), receita tarifária (3.2.1.A), estacionamento (5.2.2.A) e
   subsídios (3.2.1.B e 3.2.1.C). Por isso essas candidatas não têm nenhum
   município no painel 2024–26. A correção cabe no `data-pemob`, antes da
   fase 2.
2. **Ano de referência dos fluxos.** Passageiros, quilômetros percorridos,
   receitas, multas e viagens no horário se referem ao ano anterior à edição.
   A edição de 2021 pergunta sobre 2020, então os saltos de passageiros (14% a
   32% dos pares) misturam a pandemia com erros de resposta.
3. **Frota de ônibus.** A pergunta 1.5.1.A cobre só ônibus convencionais. A
   frota total soma convencionais, articulados (1.5.1.E), biarticulados
   (1.5.1.I) e micro-ônibus (1.5.1.M).
4. **Percentuais como fração.** Viagens no horário (2.6.2.A) estão gravadas
   entre 0 e 1, com uma exceção: um valor de 98, escrito na escala de 0 a 100.
   Os outros 21 outliers vão de 1% a 77% de pontualidade. Como a maioria das
   cidades informa perto de 93%, a regra marca qualquer valor bem abaixo disso,
   e cada caso precisa de conferência.
5. **Marcações instáveis.** Entre 5% e 21% das respostas sim/não mudam de uma
   edição para a seguinte. As mais estáveis são bilhetagem eletrônica e
   inspeção de caminhões (5%); as menos estáveis são Zona 30 (16%) e
   estreitamento da via (21%). Um município que tem plano de mobilidade em um ano
   e não tem no seguinte indica erro de resposta mais do que mudança real.
6. **Ciclovias e ciclofaixas.** 37 e 50 respostas continuam pendentes na
   revisão de candidatos a erro de unidade do `data-pemob`. As séries tratadas
   preenchem 47 e 44 lacunas de uma edição.
7. **Trilhos e zeros.** Nas perguntas sobre extensão de metrô, trem, VLT e
   monotrilho, de 63% a 99% dos valores válidos são zero. Municípios sem o
   sistema respondem 0, então a cobertura útil é a coluna "Com valor > 0",
   com poucas cidades por modo. As estações (1.4.1.E) têm valor positivo em
   24 municípios em 2026, mais do que os que informam extensão de trilhos.
   A fase 2 precisa conferir se essas respostas contam estações de BRT ou
   terminais.
8. **Redação estável.** Nenhuma candidata mudou o texto da pergunta desde
   2021. A comparação com 2019 e 2020 depende da revisão do crosswalk do
   `data-pemob`, porque essas edições guardam rótulos curtos.

## Medidas

- **Cidades 2026:** municípios com valor válido na edição de 2026.
- **Com valor > 0:** municípios com valor válido e positivo em 2026.
- **Painel 2024–26:** municípios com valor válido nas três últimas edições.
- **Parse:** respostas lidas como número entre todas as respostas.
- **Zeros:** zeros entre os valores válidos.
- **Saltos:** pares de edições consecutivas da pesquisa, na mesma cidade, em
  que o valor mais que triplica ou cai a menos de um terço. Uma edição que não
  fez a pergunta interrompe o par.
- **Outliers:** valores a mais de 3,5 desvios robustos da mediana da edição,
  em escala log.
- **Trocas entre edições:** pares de edições consecutivas em que a marcação
  sim/não muda.

Um valor válido é uma resposta lida como número, sem pendência de revisão. Os
valores imputados pelo `data-pemob` não contam.
