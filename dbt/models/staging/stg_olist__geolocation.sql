-- A fonte tem várias coordenadas por prefixo de CEP. Mantemos uma linha por
-- prefixo, com a mediana das coordenadas e a UF mais frequente.
select
    geolocation_zip_code_prefix as zip_code_prefix,
    percentile_cont(0.5) within group (order by geolocation_lat::numeric) as latitude,
    percentile_cont(0.5) within group (order by geolocation_lng::numeric) as longitude,
    mode() within group (order by upper(geolocation_state)) as state,
    count(*) as source_rows
from {{ source('olist', 'geolocation') }}
group by 1
