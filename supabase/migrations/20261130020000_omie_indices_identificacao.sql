-- Evita reler e descompactar todos os recebimentos para cada título.
-- Índices apenas: não muda critérios de vínculo, valores ou datas.
create index if not exists bsq_rec_titulo_omie_idx
  on public.bsq_registros ((registro->'omie'->>'titulo'))
  where colecao='rec';

-- Identificação de documento pela mesma recorrência e cliente.
create index if not exists bsq_titulo_cliente_recorrencia_idx
  on public.bsq_registros ((registro->>'cpf'),
    (registro->'original'->'detalhes'->>'nCodTitRepet'))
  where colecao='titulo' and not apagado
    and registro->>'grupo'='CONTA_A_RECEBER';

analyze public.bsq_registros;
