-- desaparecen
select count(*)
  from av30_param_terreno.valor_terreno v1
  left join av30_param_terreno.valor_terreno v2
        on v2.id_param = 100
       and v2.cod_comuna = v1.cod_comuna
       and v2.cod_ah = v1.cod_ah
 where v1.id_param = 21
   and v2.id_param is null;

-- nuevos
select count(*)
  from av30_param_terreno.valor_terreno v1
  left join av30_param_terreno.valor_terreno v2
        on v2.id_param = 21
       and v2.cod_comuna = v1.cod_comuna
       and v2.cod_ah = v1.cod_ah
 where v1.id_param = 100
   and v2.id_param is null;

-- se mantienen
select count(*)
  from av30_param_terreno.valor_terreno v1
  join av30_param_terreno.valor_terreno v2
        on v2.id_param = 21
       and v2.cod_comuna = v1.cod_comuna
       and v2.cod_ah = v1.cod_ah
       and v2.valor = v1.valor
 where v1.id_param = 100;
 
 -- se modifican
select count(*)
  from av30_param_terreno.valor_terreno v1
  join av30_param_terreno.valor_terreno v2
        on v2.id_param = 21
       and v2.cod_comuna = v1.cod_comuna
       and v2.cod_ah = v1.cod_ah
       and v2.valor <> v1.valor
 where v1.id_param = 100;