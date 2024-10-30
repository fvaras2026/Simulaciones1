-- export en mysql
select 'id_proceso',
       'rol_cnp',
       'avaluo_total',
       'exencion_comuna',
       'exencion_destino',
       'exencion_hijos',
       'exencion_plenos_derechos',
       'cod_exencion',
       'ano_exencion',
       'coef_exencion',
       'exencion_coeficiente',
       'tipo_exencion',
       'avaluo_exento',
       'cuota_sin_alza_gradual'
 union all
select *
  from (
select 41,
       sag.rol,
       sag.avaluo,
       coalesce(e.avaluo_exento_comuna, 0) exencion_comuna,
       coalesce(e.avaluo_exento_destino, 0) exencion_destino,
       coalesce(e.avaluo_exento_partes, 0) exencion_hijos,
       coalesce(e.avaluo_exento_plenos_derechos, 0) exencion_plenos_derechos,
       f.cod_exencion,
       f.ano_exencion,
       f.factor_exencion,
       f.avaluo_exento exencion_coeficiente,
       e.tipo_avaluo_exento tipo_exencion,
       coalesce(sag.avaluo_exento, 0) avaluo_exento,
       coalesce(sag.cuota_sin_alza_gradual, 0) cuota_sag
  from av30_proceso.proceso s
  join av30_proceso.proceso s0
        on s0.eac = '17'
       and s0.es_final = 1
  left join av30_proceso.param_proceso pp
        on pp.id = s.id_param_proceso
  join av30_catastro.catastro sc
        on sc.id = s.id_catastro
  join av30_catastro.predio p
        on p.id_catastro = s.id_catastro
       and p.tipo not in ('BC', 'PA')
  join comunas c 
        on c.cod_comuna = p.cod_comuna
  left join av30_simulacion.predio_avaluo_exento e
        on e.id_proceso = s0.id 
       and e.rol = p.rol
  left join av30_simulacion.predio_exencion_factor f
        on f.id_proceso = s0.id 
       and f.rol = p.rol
  left join av30_catastro.catastro_cuota_sag ccs
        on ccs.id_catastro = s.id_catastro
  left join av30_catastro.cuota_sag sag
        on sag.id_catastro_cuota_sag = ccs.id
       and sag.rol = p.rol
 where s.eac = '18'
   and s.simulacion = 4
) t
  into outfile 'E:/Reavaluo_SNE_2023/REAV_SNE_2025/varios/giro.csv' 
fields terminated by ';' 
 lines terminated by '\n';

-- version anterior
select 'id_proceso',
       'rol_cnp',
       'avaluo_total',
       'exencion_comuna',
       'exencion_destino',
       'exencion_hijos',
       'exencion_plenos_derechos',
       'cod_exencion',
       'ano_exencion',
       'coef_exencion',
       'exencion_coeficiente',
       'tipo_exencion',
       'avaluo_exento',
       'cuota_sin_alza_gradual'
 union all
select *
  from (
select 41,
       a.rol,
       a.avaluo,
       coalesce(e.avaluo_exento_comuna, 0) exencion_comuna,
       coalesce(e.avaluo_exento_destino, 0) exencion_destino,
       coalesce(e.avaluo_exento_partes, 0) exencion_hijos,
       coalesce(e.avaluo_exento_plenos_derechos, 0) exencion_plenos_derechos,
       f.cod_exencion,
       f.ano_exencion,
       f.factor_exencion,
       f.avaluo_exento exencion_coeficiente,
       e.tipo_avaluo_exento tipo_exencion,
       coalesce(e.avaluo_exento, 0) avaluo_exento,
       coalesce(cb.cuota_sag_semestral, 0) cuota_sag
  from av30_proceso.proceso s
  join av30_catastro.predio p
        on p.id_catastro = s.id_catastro
  join comunas c 
        on c.cod_comuna = p.cod_comuna
  join av30_simulacion.predio_avaluo a
        on a.id_proceso = s.id 
       and a.rol = p.rol
  left join av30_simulacion.predio_avaluo_exento e
        on e.id_proceso = s.id 
       and e.rol = a.rol
  left join av30_simulacion.predio_exencion_factor f
        on f.id_proceso = s.id 
       and f.rol = a.rol
  left join av30_simulacion.cuota_base cb
        on cb.id_proceso = s.id 
       and cb.rol = a.rol
 where s.eac = '17'
   and s.es_final = 1
) t
  into outfile 'E:/Reavaluo_SNE_2023/REAV_SNE_2025/varios/giro.csv' 
fields terminated by ';' 
 lines terminated by '\n';
