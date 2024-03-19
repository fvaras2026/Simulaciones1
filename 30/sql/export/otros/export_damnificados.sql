select 'comuna_actual',
       'manzana_actual',
       'predio_actual',
       'comuna_cnp',
       'manzana_cnp',
       'predio_cnp',
       'tipo',
       'avaluo'
 union all
select *
  from (
select cast(p.cod_comuna as unsigned),
       cast(p.manzana as unsigned),
       cast(p.num_predio as unsigned),
       cast(p.cod_comuna_cnp as unsigned),
       cast(p.manzana_cnp as unsigned),
       cast(p.num_predio_cnp as unsigned),
       case p.tipo
            when 'RI' then 'individual'
            when 'RP' then 'padre'
            when 'PA' then 'hijo'
            when 'BC' then 'bien común'
            else           ''
       end,
       round(coalesce(ipc.factor_actualizacion, 1) * a.avaluo)
  from avaluo30.v_ultima_simulacion s
  join av30_proceso.param_proceso pp
        on pp.id = s.id_param_proceso
  join av30_proceso.eac eac
        on eac.eac = s.eac
  join av30_catastro.predio p -- predio catastro
        on p.id_proceso = s.id_catastro
  join av30_simulacion.predio_avaluo a
        on a.id_proceso = s.id
       and a.rol = p.rol
  join av30_simulacion.cuota_semestral c
        on c.id_proceso = s.id 
       and c.rol = p.rol 
       and c.cuota = 1
  join av30_param_predio.damnificado dmn
        on dmn.id_param = s.id_param_damnificado
       and dmn.rol = p.rol
  left join av30_general.cambio_moneda ipc -- cambio moneda desde eac destino a moneda actual
        on ipc.moneda1 = eac.moneda
       and ipc.moneda2 = pp.moneda_simulacion
 where round(coalesce(ipc.factor_actualizacion, 1) * a.avaluo) < 200000000
 order by
       p.cod_comuna,
       p.manzana,
       p.num_predio
       ) t
  into outfile 'E:/Reavaluo_SNE_2023/REAV_AGRICOLA_2024/sim/nomina.csv' 
fields terminated by ',' 
 lines terminated by '\n';
