# Roadmap do painel de mobilidade do ONMS

Atualizado em 4 de dezembro de 2026. Este arquivo é a fonte única de
prioridades e status do painel.

## Objetivo

Substituir o dashboard PEMOB do portal do ONMS por um painel analítico que
acompanha poucos indicadores confiáveis sobre os temas centrais do ONMS. O
painel combina o PEMOB com fontes externas, como população, PIB per capita,
óbitos no trânsito e frota de veículos.

O primeiro resultado é uma lista aprovada de variáveis e indicadores.

- **Variável** é um valor bruto com processamento mínimo, por exemplo o
  número de bicicletas compartilhadas depois de tratar os valores faltantes.
- **Indicador** é uma transformação de uma ou mais variáveis, por exemplo
  bicicletas por habitante ou automóveis por adulto.

## Decisões

| Data | Decisão |
|---|---|
| 2026-11-30 | Qualidade vem antes de cobertura. Um indicador pode ter poucas cidades se os valores forem precisos. |
| 2026-11-30 | O painel mostra só dados relevantes para o ONMS e deixa o restante na tabela e no Dataverse. |
| 2026-11-30 | As cores seguem o manual de marca do ONMS (`marca-onms`) ou o insperplot. |
| 2026-12-01 | Os temas centrais são transporte público coletivo, mobilidade a pé, mobilidade a bicicleta, logística urbana sustentável e segurança viária. |
| 2026-12-01 | O público principal são gestores e técnicos municipais. |
| 2026-12-01 | A versão 1 usa população, PIB per capita, óbitos no trânsito (DATASUS) e frota de veículos (SENATRAN) como fontes externas. |
| 2026-12-01 | Este repositório produz o painel inteiro. O `data-pemob` continua como fonte do PEMOB e é lido por uma cópia fixa com manifest. |
| 2026-12-01 | O nome atual do dashboard continua por enquanto. |
| 2026-12-01 | Os trilhos entram como candidatas, limitados à extensão da rede e às estações. |
| 2026-12-01 | Logística urbana continua no painel, com as candidatas disponíveis, até haver fonte melhor. |
| 2026-12-01 | Plano de mobilidade, conselho e fundo formam um bloco transversal, fora dos cinco temas. |
| 2026-12-01 | O parser do `data-pemob` passa a ler os números de 2025 gravados em formato americano antes da fase 2. |

## Fases

Cada ✋ marca uma aprovação de Vinicius antes da fase seguinte.

### Fase 0. Estrutura do repositório

- [x] Criar o repositório com `renv`, testes e documentação.
- [x] Importar os arquivos do PEMOB de uma release fixa do `data-pemob` e
  conferir os MD5 do rascunho do Dataverse (`scripts/import_pemob.R`).
- [x] Trazer a [planilha de revisão](review/dashboard/README.md) e a
  exportação do portal para as edições de 2025 e 2026
  (`R/build_pemob_portal.R`).

### Fase 1. Inventário de candidatas

Listar as variáveis candidatas de cada tema e as variáveis de contexto, com a
evidência de qualidade de cada uma: cobertura por edição, taxa de parse,
proporção de zeros, saltos entre edições, mudanças de redação, unidade e
outliers. Registrar os temas sem dados, como logística urbana, que não tem
pergunta sobre carga no PEMOB.

- [x] Inventário com a evidência de cada candidata
  ([docs/fase-1-inventario.md](docs/fase-1-inventario.md)).
- [ ] Corrigir no `data-pemob` os números de 2025 em formato americano e
  atualizar a cópia fixa.
- [ ] ✋ Revisar a lista de candidatas.

### Fase 2. Regra de precisão para variáveis

Aprovar uma variável quando a definição é estável entre edições, a unidade
foi verificada, os outliers foram revisados e, quando houver fonte externa, os
valores batem com ela. Exemplos: frota de ônibus contra a SENATRAN, km
cicloviários contra o CicloMapa, tarifa contra decretos municipais. Cada
variável recebe uma decisão (aprovada, aprovada com ressalva ou rejeitada) e
um motivo.

- [ ] ✋ Aprovar a lista de variáveis.

### Fase 3. Indicadores

Especificar cada indicador com numerador, denominador, multiplicador, unidade,
regra do ano de referência, sentido de leitura, tema e grupo de pares.

- [ ] ✋ Aprovar os indicadores.
- [ ] Validar a lista com o time do ONMS.

### Fase 4. Fontes externas e formato dos dados

Construir um pipeline por fonte: população e PIB municipal (IBGE), óbitos no
trânsito (SIM/DATASUS) e frota por tipo (SENATRAN). Exportar um arquivo longo
com uma linha por município, indicador e ano, acompanhado do registro de
indicadores e de uma checagem de esquema.

- [ ] ✋ Aprovar o formato dos dados.

### Depois da fase 4

O protótipo em HTML das três telas (panorama, perfil da cidade e explorar) e a
entrega ao Lucas Tavares, que integra o painel ao portal.

## Questões em aberto

1. A paleta vermelha do manual cobre segurança viária e bicicleta. Uma das
   duas precisa de outra paleta.
2. A versão 1 cobre só municípios. Regiões metropolitanas entram depois, se
   tiverem indicadores que passem na regra de precisão.

## Nomes propostos

- Monitor da Mobilidade Urbana
- Indicadores ONMS de Mobilidade
- Painel da Mobilidade Sustentável
