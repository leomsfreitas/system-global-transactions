-- Indicadores economicos que faltavam na base local, preenchidos por pesquisa manual (assistente de IA)
-- em 10/12/2026. Nao vem de nenhum conector do sistema: as linhas ficam na fonte PESQUISA_MANUAL, para
-- dar para identificar e remover. So preenche lacunas: nenhum valor existente e alterado, e nenhum destes
-- tipos entra no calculo do indice geopolitico (que usa estabilidade politica, inflacao dos paises e o PIB
-- dos membros do euro), entao indices, fatores e conversoes continuam iguais.
-- Valores FIXOS: a pesquisa foi feita uma vez, nesta data. Nem a plataforma nem a pagina de demo consultam IA
-- em tempo de execucao; para atualizar, edite os numeros abaixo e suba a demo de novo.
-- Idempotente (ON CONFLICT DO NOTHING). Para remover tudo:
--   DELETE FROM indicador_economico WHERE fonte_id = (SELECT id FROM fonte_dados WHERE codigo = 'PESQUISA_MANUAL');
--
-- Fontes consultadas:
--   Juros (taxa basica vigente em 10/12/2026):
--     AU RBA cash rate 4,85% (mantida em 08/12/2026)      https://www.rba.gov.au/media-releases/2026/mr-26-19.html
--     CA BoC overnight rate 2,75% (alta em 09/12/2026)    https://www.bankofcanada.ca/2026/12/fad-press-release-2026-12-09/
--     CH SNB policy rate 0% (mantida em 10/12/2026)        noticias de 10/12/2026 (finews.com, babypips.com)
--     CN LPR de 1 ano 3,00% (mantida em 20/11/2026)        https://www.chinadailyhk.com/article/642965
--     GB BoE Bank Rate 4,00% (alta em 05/11/2026)          https://www.bankofengland.co.uk/monetary-policy-summary-and-minutes/2026/november-2026
--     JP BoJ taxa overnight 1,25% (set/2026, mantida out)  https://www.morningstar.com/news/dow-jones/2026102920923/bank-of-japan-holds-fire-while-signaling-rate-hikes-ahead
--     EU BCE taxa de deposito 2,50% (desde 16/09/2026)     https://ecb.europa.eu/press/pr/date/2026/html/ecb.mp260910~314e508016.en.html
--   Inflacao EU: HICP da zona do euro, previa de nov/2026: 3,7% (Eurostat, 01/12/2026)
--   PIB 2025 em US$ correntes: Banco Mundial, NY.GDP.MKTP.CD (base atualizada em 11/11/2026);
--     para EU usa o agregado "Euro area" (EMU), coerente com o indice da EU (media da zona do euro).

INSERT INTO fonte_dados (codigo, nome, url_base, tipo, ativa)
VALUES ('PESQUISA_MANUAL', 'Pesquisa manual (IA): bancos centrais, Eurostat e Banco Mundial', 'manual://pesquisa', 'INDICADOR', FALSE)
ON CONFLICT (codigo) DO NOTHING;

INSERT INTO indicador_economico (pais_id, tipo, valor, periodo, fonte_id)
SELECT p.id, x.tipo, x.valor, x.periodo::date, f.id
FROM (VALUES
        ('AU', 'JUROS',    4.85,                '2026-12-01'),
        ('CA', 'JUROS',    2.75,                '2026-12-01'),
        ('CH', 'JUROS',    0.00,                '2026-12-01'),
        ('CN', 'JUROS',    3.00,                '2026-12-01'),
        ('GB', 'JUROS',    4.00,                '2026-12-01'),
        ('JP', 'JUROS',    1.25,                '2026-12-01'),
        ('EU', 'JUROS',    2.50,                '2026-12-01'),
        ('EU', 'INFLACAO', 3.70,                '2026-11-01'),
        ('AU', 'PIB',      1798518933689.21,    '2025-01-01'),
        ('CA', 'PIB',      2319899772425.92,    '2025-01-01'),
        ('CH', 'PIB',      1043529899250.92,    '2025-01-01'),
        ('CN', 'PIB',      19498039388042.60,   '2025-01-01'),
        ('GB', 'PIB',      4002587541846.01,    '2025-01-01'),
        ('JP', 'PIB',      4435162999976.94,    '2025-01-01'),
        ('MX', 'PIB',      1832641364775.52,    '2025-01-01'),
        ('EU', 'PIB',      18010000307247.00,   '2025-01-01')
     ) AS x(pais, tipo, valor, periodo)
     JOIN pais p ON p.codigo_iso = x.pais
     JOIN fonte_dados f ON f.codigo = 'PESQUISA_MANUAL'
ON CONFLICT DO NOTHING;
