# Fase 1. Evidência por tema

Gerado por `scripts/write_inventory_tables.R` a partir de
`registry/candidates_pemob_evidence.csv`. As medidas estão definidas em
`docs/fase-1-inventario.md`.

## Transporte coletivo

| Candidata | Código | Cidades 2026 | Com valor > 0 | Painel 2024–26 | Parse | Zeros | Saltos | Outliers |
|---|---|---|---|---|---|---|---|---|
| Tarifa do ônibus | 3.1.1.A | 96 | 96 | 49 | 100% | 0% | 0% | 5 |
| Frota de ônibus | 1.5.1.A | 75 | 75 | 27 | 100% | 0% | 3% | 1 |
| Frota de ônibus articulados | 1.5.1.E | 24 | 24 | 9 | 100% | 27% | 4% | 2 |
| Frota de micro-ônibus | 1.5.1.M | 30 | 30 | 13 | 100% | 3% | 12% | 0 |
| Ônibus com plataforma elevatória | 1.5.1.D | 66 | 66 | 22 | 100% | 2% | 6% | 0 |
| Ônibus de piso baixo | 1.5.1.C | 25 | 25 | 4 | 100% | 41% | 11% | 0 |
| Idade média da frota de ônibus | 2.3.1.A | 58 | 58 | 20 | 99% | 0% | 1% | 6 |
| Ônibus elétricos na frota | 7.1.1.B | 20 | 16 | 9 | 100% | 39% | 22% | 6 |
| Quilômetros percorridos por ônibus | 1.7.1.A | 64 | 64 | 19 | 99% | 0% | 20% | 12 |
| Passageiros de ônibus pagantes comuns | 3.4.1.A | 53 | 53 | 21 | 99% | 0% | 32% | 4 |
| Passageiros de ônibus com vale-transporte | 3.4.1.B | 48 | 48 | 18 | 99% | 1% | 14% | 13 |
| Passageiros de ônibus estudantes | 3.4.1.C | 49 | 49 | 20 | 99% | 1% | 31% | 13 |
| Passageiros de ônibus em integração | 3.4.1.D | 43 | 43 | 16 | 99% | 3% | 15% | 2 |
| Passageiros de ônibus com gratuidade | 3.4.1.E | 47 | 47 | 18 | 99% | 1% | 17% | 11 |
| Passageiros equivalentes de ônibus | 3.4.1.F | 48 | 48 | 16 | 99% | 1% | 19% | 10 |
| Velocidade média do ônibus em tráfego misto | 2.1.2 | 72 | 72 | 28 | 100% | 1% | 1% | 12 |
| Velocidade média do ônibus em faixas exclusivas | 2.1.1.C | 42 | 42 | 18 | 100% | 18% | 1% | 5 |
| Viagens de ônibus no horário programado | 2.6.2.A | 57 | 57 | 23 | 99% | 1% | 1% | 22 |
| Viagens de ônibus incompletas | 2.6.2.I | 59 | 55 | 23 | 100% | 12% | 24% | 3 |
| Extensão de faixas exclusivas de ônibus | 1.6.1.F | 48 | 41 | 19 | 99% | 20% | 12% | 0 |
| Extensão de corredores de ônibus | 1.6.1.E | 35 | 26 | 15 | 99% | 34% | 11% | 1 |
| Extensão de vias exclusivas de BRT | 1.6.1.D | 22 | 14 | 6 | 100% | 65% | 4% | 3 |
| Pontos de embarque | 1.4.2 | 86 | 86 | 40 | 100% | 0% | 4% | 11 |
| Pontos de embarque com abrigo | 1.4.3 | 81 | 81 | 38 | 100% | 0% | 4% | 6 |
| Receita tarifária do ônibus | 3.2.1.A | 42 | 42 | 13 | 99% | 0% | 20% | 9 |
| Subsídio a passageiros do ônibus | 3.2.1.B | 19 | 19 | 2 | 100% | 12% | 20% | 5 |
| Subsídio ao sistema de ônibus | 3.2.1.C | 13 | 13 | 3 | 100% | 8% | 29% | 2 |
| Viagens por transporte coletivo (pesquisa OD) | 4.7.1.I | 26 | 25 | 10 | 100% | 7% | 3% | 6 |
| Extensão da rede de metrô | 1.6.1.I | 17 | 6 | 3 | 100% | 82% | 0% | 1 |
| Extensão da rede de trem | 1.6.1.J | 23 | 14 | 5 | 100% | 63% | 9% | 3 |
| Extensão da rede de VLT | 1.6.1.K | 18 | 5 | 1 | 100% | 88% | 10% | 0 |
| Extensão da rede de monotrilho | 1.6.1.L | 15 | 0 | 0 | 100% | 99% |  | 0 |
| Estações metroferroviárias | 1.4.1.E | 25 | 24 | 13 | 100% | 32% | 1% | 0 |
| Estações metroferroviárias acessíveis a pessoas com deficiência física | 1.4.1.F | 22 | 21 | 10 | 100% | 37% | 0% | 0 |

| Candidata | Código | Cidades 2026 | Painel 2024–26 | Sim em 2026 | Trocas entre edições |
|---|---|---|---|---|---|
| Informação em tempo real aos usuários | 13.1.1 | 93 | 46 | 63% | 15% |
| Bilhetagem eletrônica | 13.1.1 | 93 | 46 | 95% | 5% |

## A pé

| Candidata | Código | Cidades 2026 | Com valor > 0 | Painel 2024–26 | Parse | Zeros | Saltos | Outliers |
|---|---|---|---|---|---|---|---|---|
| Extensão de vias exclusivas de pedestres | 1.6.1.A | 54 | 50 | 21 | 99% | 19% | 20% | 9 |
| Extensão de vias temporárias de pedestres | 1.6.1.B | 36 | 29 | 8 | 99% | 41% | 15% | 3 |
| Extensão de calçadas | 1.6.1.C | 31 | 29 | 10 | 99% | 15% | 16% | 5 |
| Viagens a pé (pesquisa OD) | 4.7.1.G | 26 | 24 | 10 | 100% | 11% | 0% | 13 |

## Bicicleta

| Candidata | Código | Cidades 2026 | Com valor > 0 | Painel 2024–26 | Parse | Zeros | Saltos | Outliers |
|---|---|---|---|---|---|---|---|---|
| Extensão de ciclovias | 1.6.1.G | 61 | 61 | 24 | 91% | 6% | 3% | 0 |
| Extensão de ciclofaixas | 1.6.1.H | 63 | 61 | 24 | 88% | 12% | 7% | 1 |
| Frota de bicicletas compartilhadas | 1.5.1.AC | 11 | 11 | 4 | 100% | 0% | 0% | 1 |
| Viagens de bicicleta (pesquisa OD) | 4.7.1.H | 26 | 23 | 10 | 100% | 12% | 1% | 0 |

## Logística urbana

| Candidata | Código | Cidades 2026 | Painel 2024–26 | Sim em 2026 | Trocas entre edições |
|---|---|---|---|---|---|
| Plano de mobilidade trata do transporte de carga | 4.6.1 | 69 | 32 | 75% | 15% |
| Plano de mobilidade trata de áreas e horários de circulação restrita | 4.6.1 | 69 | 32 | 61% | 15% |
| Inspeção veicular ambiental de caminhões | 7.3.1 | 96 | 50 | 3% | 5% |

## Segurança viária

| Candidata | Código | Cidades 2026 | Com valor > 0 | Painel 2024–26 | Parse | Zeros | Saltos | Outliers |
|---|---|---|---|---|---|---|---|---|
| Equipamentos de fiscalização de velocidade | 9.1.3 | 65 | 65 | 30 | 97% | 9% | 9% | 8 |
| Agentes de trânsito em exercício | 9.1.2 | 81 | 81 | 38 | 100% | 0% | 4% | 2 |
| Arrecadação com multas de trânsito | 9.1.4 | 59 | 59 | 22 | 100% | 0% | 11% | 3 |

| Candidata | Código | Cidades 2026 | Painel 2024–26 | Sim em 2026 | Trocas entre edições |
|---|---|---|---|---|---|
| Zona 30 | 9.1.1 | 96 | 50 | 48% | 16% |
| Dispositivos físicos de redução de velocidade | 9.1.1 | 96 | 50 | 94% | 10% |
| Estreitamento ou mudança de alinhamento da via | 9.1.1 | 96 | 50 | 72% | 21% |

## Transversal

| Candidata | Código | Cidades 2026 | Com valor > 0 | Painel 2024–26 | Parse | Zeros | Saltos | Outliers |
|---|---|---|---|---|---|---|---|---|
| Ano do plano de mobilidade | 4.4.2 | 73 | 73 | 37 | 100% | 0% | 0% | 5 |

| Candidata | Código | Cidades 2026 | Painel 2024–26 | Sim em 2026 | Trocas entre edições |
|---|---|---|---|---|---|
| Plano de mobilidade urbana | 4.4.1 | 96 | 50 | 76% | 8% |
| Conselho municipal de mobilidade | 8.1.1 | 96 | 50 | 58% | 11% |
| Fundo municipal de transporte | 12.2.1 | 96 | 50 | 48% | 14% |
| Pesquisa origem-destino realizada | 4.7.1 | 96 | 50 | 56% | 10% |

