insert into diferencia(
       id_simulacion_1,
       id_simulacion_2,
       rol,
       rol_actual,
       tipo,
       cod_comuna,
       cod_comuna_actual,
       tipo_linea,
       num_linea,
       situacion)
select id_simulacion_1,
       id_simulacion_2,
       rol,
       rol_actual,
       tipo,
       cod_comuna,
       cod_comuna_actual,
       tipo,
       num_linea,
       'factores terreno diferentes'
  from sim_linea_comp
 where tipo_terreno = 1
   and factores_terreno_iguales = 0;

insert into diferencia(
       id_simulacion_1,
       id_simulacion_2,
       rol,
       rol_actual,
       tipo,
       cod_comuna,
       cod_comuna_actual,
       tipo_linea,
       num_linea,
       situacion)
select id_simulacion_1,
       id_simulacion_2,
       rol,
       rol_actual,
       tipo,
       cod_comuna,
       cod_comuna_actual,
       tipo,
       num_linea,
       'factores construccion diferentes'
  from sim_linea_comp
 where tipo_construccion = 1
   and factores_construccion_iguales = 0;

insert into diferencia(
       id_simulacion_1,
       id_simulacion_2,
       rol,
       rol_actual,
       tipo,
       cod_comuna,
       cod_comuna_actual,
       tipo_linea,
       num_linea,
       monto_diferencia,
       situacion)
select id_simulacion_1,
       id_simulacion_2,
       rol,
       rol_actual,
       tipo,
       cod_comuna,
       cod_comuna_actual,
       tipo,
       num_linea,
       abs(coalesce(avaluo_1, 0) - coalesce(avaluo_2, 0)),
       'avaluo construccion diferente'
  from sim_linea_comp
 where tipo_construccion = 1
   and factores_construccion_iguales = 1
   and abs(coalesce(avaluo_1, 0) - coalesce(avaluo_2, 0)) > 1;

select c.rol,
       c.rol_actual,
       c.tipo,
       c.cod_comuna,
       a.avaluo_lineas_terreno av_terreno_a,
       i.avaluo_lineas_terreno av_terreno_i,
       a.avaluo_lineas_construccion av_construccion_a,
       i.avaluo_lineas_construccion av_construccion_i,
       a.avaluo_global av_global_a,
       i.avaluo_global av_global_i,
       a.factor_avaluo_global factor_av_global_a,
       i.factor_avaluo_global factor_av_global_i,
       a.avaluo_partes av_partes_a,
       i.avaluo_partes av_partes_i,
       a.avaluo_bienes_comunes av_bienes_comunes_a,
       i.avaluo_bienes_comunes av_bienes_comunes_i,
       a.avaluo_total_externo av_externo_a,
       i.avaluo_total_externo av_externo_i,
       a.avaluo_total av_total_a,
       i.avaluo_total av_total_i,
       a.avaluo_total - i.avaluo_total dif_av_total       
  from sim_predio_comp c 
  join sim_predio a
        on a.id_simulacion = 42
       and a.rol = c.rol
  join sim_predio i
        on i.id_simulacion = 40
       and i.rol = c.rol
  left join diferencia d on d.rol = c.rol 
 where c.situacion_avaluo = '-' 
   and c.avaluo_1 != c.avaluo_2 
   and d.rol is null
 order by abs(a.avaluo_total - i.avaluo_total) desc
 limit 200;