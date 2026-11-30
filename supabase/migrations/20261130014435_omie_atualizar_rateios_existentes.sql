create or replace function public.bsq_omie_aplicar_pagina(p_revisao bigint,p_itens jsonb)
returns jsonb language plpgsql security invoker set search_path=public as $$
declare atual bigint; quantidade integer := 0; item record;
begin
  perform pg_advisory_xact_lock(hashtext('bsq_vinculo_financeiro'));
  select revisao into atual from public.bsq_conciliacao_estado where id=true for update;
  if p_revisao is null or p_revisao<0 or atual is null or atual is distinct from p_revisao then
    raise exception using errcode='40001',message='A conciliação mudou os dados durante a sincronização. A página precisa de nova leitura';
  end if;
  if jsonb_typeof(p_itens) is distinct from 'array' then raise exception 'Página Omie inválida'; end if;
  if exists(select 1 from jsonb_array_elements(p_itens) it where
      jsonb_typeof(it) is distinct from 'object' or
      coalesce(it->>'colecao','') not in ('venda','rec','titulo','cx','cliente','movbanco') or
      coalesce(length(trim(it->>'id')),0)=0 or
      jsonb_typeof(it->'registro') is distinct from 'object' or
      it->'registro'->>'id' is distinct from it->>'id') then
    raise exception 'Registro ou coleção inválida na página Omie';
  end if;
  -- Um título pode aparecer novamente na mesma página, e uma venda pode
  -- receber parcelas redirecionadas. A última versão calculada é a final.
  -- BEFORE INSERT roda antes de ON CONFLICT: um rateio já existente era
  -- recusado como novo. UPDATE preserva todas as proteções do trigger,
  -- sem habilitar a exceção reservada à rotina de divisão entre contratos.
  for item in
    select distinct on(it->>'colecao',it->>'id')
      it->>'colecao' as colecao,it->>'id' as id,it->'registro' as registro
    from jsonb_array_elements(p_itens) with ordinality as pagina(it,ordem)
    order by it->>'colecao',it->>'id',ordem desc
  loop
    update public.bsq_registros r set registro=item.registro,
      atualizado_em=coalesce((item.registro->>'atualizadoEm')::timestamptz,now()),
      apagado=coalesce(item.registro->>'apagadoEm','')<>''
    where r.colecao=item.colecao and r.id=item.id;
    if not found then
      insert into public.bsq_registros(colecao,id,registro,atualizado_em,apagado)
      values(item.colecao,item.id,item.registro,
        coalesce((item.registro->>'atualizadoEm')::timestamptz,now()),
        coalesce(item.registro->>'apagadoEm','')<>'');
    end if;
    quantidade := quantidade + 1;
  end loop;
  return jsonb_build_object('ok',true,'quantidade',quantidade);
end $$;

revoke all on function public.bsq_omie_aplicar_pagina(bigint,jsonb) from public,anon,authenticated;
grant execute on function public.bsq_omie_aplicar_pagina(bigint,jsonb) to service_role;
