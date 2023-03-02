insert into avaluo30.contribucion(
       id_proceso,
       rol,
       avaluo,
       avaluo_exento,
       cuota_sin_alza_gradual)

select ca.id,
       c.rol,
       c.avaluo_total,
       c.avaluo_exento,
       c.cuota_sin_alza_gradual
  from avaluo20.v_ultima_simulacion s 
  join avaluo20.contribucion c on c.id_proceso = s.id_catastro
  cross join avaluo30.v_ultimo_catastro ca;
