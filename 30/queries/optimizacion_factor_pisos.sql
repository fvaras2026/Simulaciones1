-- templates
select op.iteracion,
       op.factor1,
       op.factor2,
       op.factor3,
       op.factor4,
       op.factor5,
       sum(case when a.avaluo / 38362.1 / m.valor <= 0.3 then 1 else 0 end) rango_muy_bajo_0,
       sum(case when 0.3  < a.avaluo / 38362.1 / m.valor and a.avaluo / 38362.1 / m.valor <= 0.42 then 1 else 0 end) rango_bajo_0,
       sum(case when 0.42 < a.avaluo / 38362.1 / m.valor and a.avaluo / 38362.1 / m.valor <= 0.78 then 1 else 0 end) rango_esperado_0,
       sum(case when 0.78 < a.avaluo / 38362.1 / m.valor and a.avaluo / 38362.1 / m.valor <= 0.9  then 1 else 0 end) rango_alto_0,
       sum(case when 0.9  < a.avaluo / 38362.1 / m.valor then 1 else 0 end) rango_muy_alto_0,
       count(*)
  from av30_factor_pisos.optimizacion o
  join av30_factor_pisos.optimizacion_num_pisos np 
        on np.id_optimizacion = o.id
       and np.num_pisos = <num pisos>
  join av30_factor_pisos.optimizacion_param op 
        on op.id_optimizacion_num_pisos = np.id
  join av30_factor_pisos.optimizacion_param_predio p
        on p.id_proceso = op.id_proceso 
  join av30_simulacion.predio_avaluo a
        on a.id_proceso = op.id_proceso 
       and a.rol = p.rol 
  join av30_muestras.muestra m 
        on m.rol = p.rol
 where o.id = 2
 group by 1, 2, 3, 4, 5, 6
 order by 9 desc, 1;

-- mientras no es parte del programa...
update av30_factor_pisos.optimizacion_param op 
  join av30_factor_pisos.optimizacion_num_pisos np 
        on np.id = op.id_optimizacion_num_pisos
  join av30_factor_pisos.optimizacion o
        on o.id = np.id_optimizacion 
       and o.id = 2 
   set op.num_predios_avaluo_ok = (select count(*)
                                     from av30_factor_pisos.optimizacion_param_predio p
                                     join av30_simulacion.predio_avaluo a
                                           on a.id_proceso = op.id_proceso 
                                          and a.rol = p.rol
                                     join av30_muestras.muestra m 
                                           on m.rol = a.rol
                                    where p.id_proceso = op.id_proceso 
                                      and 0.42 < a.avaluo / 38362.1 / m.valor 
                                      and a.avaluo / 38362.1 / m.valor <= 0.78);

update av30_factor_pisos.optimizacion_param op 
  join av30_factor_pisos.optimizacion_num_pisos np 
        on np.id = op.id_optimizacion_num_pisos
  join av30_factor_pisos.optimizacion o
        on o.id = np.id_optimizacion 
       and o.id = 2 
  left join av30_factor_pisos.optimizacion_param op0
        on op0.id_optimizacion_num_pisos = op.id_optimizacion_num_pisos 
       and op0.num_predios_avaluo_ok > op.num_predios_avaluo_ok 
   set op.es_optimo = 1
 where op0.id_optimizacion_num_pisos is null;

update av30_factor_pisos.optimizacion_num_pisos np
   set np.num_predios = (select count(*)
                           from av30_factor_pisos.optimizacion_param op
                           join av30_factor_pisos.optimizacion_param_predio p
                                 on p.id_proceso = op.id_proceso
                          where op.id_optimizacion_num_pisos = np.id
                            and op.iteracion = 1 
   )
 where np.id_optimizacion = 2;

update av30_factor_pisos.optimizacion_num_pisos np
   set np.num_lineas_calidad1 = (select count(*)
                                   from av30_factor_pisos.optimizacion_param op
                                   join av30_proceso.proceso s
                                         on s.id = op.id_proceso
                                   join av30_factor_pisos.optimizacion_param_predio p
                                         on p.id_proceso = op.id_proceso
                                   join av30_catastro.linea l 
                                         on l.id_catastro = s.id_catastro 
                                        and l.rol = p.rol
                                        and l.tipo_construccion = 1
                                        and l.cod_clase = 'B'
                                        and l.calidad = 1
                                  where op.id_optimizacion_num_pisos = np.id
                                    and op.iteracion = 1 
   )
 where np.id_optimizacion = 2;

select np.num_pisos,
       op.iteracion,
       np.num_lineas_calidad1,
       op.factor1,
       np.num_lineas_calidad2,
       op.factor2,
       np.num_lineas_calidad3,
       op.factor3,
       np.num_lineas_calidad4,
       op.factor4,
       np.num_lineas_calidad5,
       op.factor5,
       sum(case when a.avaluo / 38362.1 / m.valor <= 0.3 then 1 else 0 end) rango_muy_bajo_0,
       sum(case when 0.3  < a.avaluo / 38362.1 / m.valor and a.avaluo / 38362.1 / m.valor <= 0.42 then 1 else 0 end) rango_bajo_0,
       sum(case when 0.42 < a.avaluo / 38362.1 / m.valor and a.avaluo / 38362.1 / m.valor <= 0.78 then 1 else 0 end) rango_esperado_0,
       sum(case when 0.78 < a.avaluo / 38362.1 / m.valor and a.avaluo / 38362.1 / m.valor <= 0.9  then 1 else 0 end) rango_alto_0,
       sum(case when 0.9  < a.avaluo / 38362.1 / m.valor then 1 else 0 end) rango_muy_alto_0,
       count(*)
  from av30_factor_pisos.optimizacion o
  join av30_factor_pisos.optimizacion_num_pisos np 
        on np.id_optimizacion = o.id
  join av30_factor_pisos.optimizacion_param op 
        on op.id_optimizacion_num_pisos = np.id
       and op.es_optimo = 1 
  join av30_factor_pisos.optimizacion_param_predio p
        on p.id_proceso = op.id_proceso 
  join av30_simulacion.predio_avaluo a
        on a.id_proceso = op.id_proceso 
       and a.rol = p.rol 
  join av30_muestras.muestra m 
        on m.rol = p.rol
 where o.id = 2
 group by 
       np.num_pisos,
       op.iteracion,
       op.factor1,
       op.factor2,
       op.factor3,
       op.factor4,
       op.factor5
 order by 
       np.num_pisos,
       op.iteracion;

select coalesce(p.piso_maximo, 1) num_pisos,
       sum(case when a0.avaluo / 30996.73 / m.valor <= 0.3 then 1 else 0 end) rango_muy_bajo_0,
       sum(case when 0.3  < a0.avaluo / 30996.73 / m.valor and a0.avaluo / 30996.73 / m.valor <= 0.42 then 1 else 0 end) rango_bajo_0,
       sum(case when 0.42 < a0.avaluo / 30996.73 / m.valor and a0.avaluo / 30996.73 / m.valor <= 0.78 then 1 else 0 end) rango_esperado_0,
       sum(case when 0.78 < a0.avaluo / 30996.73 / m.valor and a0.avaluo / 30996.73 / m.valor <= 0.9  then 1 else 0 end) rango_alto_0,
       sum(case when 0.9  < a0.avaluo / 30996.73 / m.valor then 1 else 0 end) rango_muy_alto_0,
       sum(case when a1.avaluo / 30996.73 / m.valor <= 0.3 then 1 else 0 end) rango_muy_bajo_1,
       sum(case when 0.3  < a1.avaluo / 30996.73 / m.valor and a1.avaluo / 30996.73 / m.valor <= 0.42 then 1 else 0 end) rango_bajo_1,
       sum(case when 0.42 < a1.avaluo / 30996.73 / m.valor and a1.avaluo / 30996.73 / m.valor <= 0.78 then 1 else 0 end) rango_esperado_1,
       sum(case when 0.78 < a1.avaluo / 30996.73 / m.valor and a1.avaluo / 30996.73 / m.valor <= 0.9  then 1 else 0 end) rango_alto_1,
       sum(case when 0.9  < a1.avaluo / 30996.73 / m.valor then 1 else 0 end) rango_muy_alto_1,
       count(*)
  from av30_muestras.muestra m
  join av30_proceso.proceso s0
        on s0.simulacion = 10
  join av30_proceso.proceso s1
        on s1.simulacion = 14
  join av30_catastro.predio p 
        on p.id_catastro = s0.id_catastro
       and p.rol = m.rol 
  join av30_simulacion.predio_avaluo a0
        on a0.id_proceso = s0.id 
       and a0.rol = m.rol 
  join av30_simulacion.predio_avaluo a1
        on a1.id_proceso = s1.id 
       and a1.rol = m.rol 
 where m.grupo2 = 'en AH con FA > 1' -- is null, = 'AH descartada'
   and p.cod_destino = 'H' -- <> 'H'
 group by 1
 order by 1;

-- resumen
select np.num_pisos,
       con_fa.count_ok_h_vig  / con_fa.count_h, 
       con_fa.count_ok_nh_vig / con_fa.count_nh, 
       sin_fa.count_ok_h_vig  / sin_fa.count_h, 
       sin_fa.count_ok_nh_vig / sin_fa.count_nh, 
       descar.count_ok_h_vig  / descar.count_h, 
       descar.count_ok_nh_vig / descar.count_nh, 
       con_fa.count_ok_h_sim  / con_fa.count_h, 
       con_fa.count_ok_nh_sim / con_fa.count_nh, 
       sin_fa.count_ok_h_sim  / sin_fa.count_h, 
       sin_fa.count_ok_nh_sim / sin_fa.count_nh, 
       descar.count_ok_h_sim  / descar.count_h, 
       descar.count_ok_nh_sim / descar.count_nh 
  from (
select distinct coalesce(p.piso_maximo, 1) num_pisos
  from av30_muestras.muestra m
  join av30_catastro.predio p
        on p.id_catastro = 12
       and p.rol = m.rol) np
  left join (
select coalesce(p.piso_maximo, 1) num_pisos,
       sum(case when p.cod_destino = 'H'
                 and 0.42 < a0.avaluo / 30996.73 / m.valor 
                 and        a0.avaluo / 30996.73 / m.valor <= 0.78 
                then 1 else 0 end) count_ok_h_vig,
       sum(case when p.cod_destino <> 'H'
                 and 0.42 < a0.avaluo / 30996.73 / m.valor 
                 and        a0.avaluo / 30996.73 / m.valor <= 0.78 
                then 1 else 0 end) count_ok_nh_vig,
       sum(case when p.cod_destino = 'H'
                 and 0.42 < a1.avaluo / 30996.73 / m.valor 
                 and        a1.avaluo / 30996.73 / m.valor <= 0.78 
                then 1 else 0 end) count_ok_h_sim,
       sum(case when p.cod_destino <> 'H'
                 and 0.42 < a1.avaluo / 30996.73 / m.valor 
                 and        a1.avaluo / 30996.73 / m.valor <= 0.78 
                then 1 else 0 end) count_ok_nh_sim,
       sum(case when p.cod_destino =  'H' then 1 else 0 end) count_h,
       sum(case when p.cod_destino <> 'H' then 1 else 0 end) count_nh
  from av30_muestras.muestra m
  join av30_proceso.proceso s0
        on s0.simulacion = 10
  join av30_proceso.proceso s1
        on s1.simulacion = 14
  join av30_catastro.predio p 
        on p.id_catastro = s0.id_catastro
       and p.rol = m.rol 
  join av30_simulacion.predio_avaluo a0
        on a0.id_proceso = s0.id 
       and a0.rol = m.rol 
  join av30_simulacion.predio_avaluo a1
        on a1.id_proceso = s1.id 
       and a1.rol = m.rol 
 where m.grupo2 = 'en AH con FA > 1'
 group by 1) con_fa on con_fa.num_pisos = np.num_pisos
  left join (
select coalesce(p.piso_maximo, 1) num_pisos,
       sum(case when p.cod_destino = 'H'
                 and 0.42 < a0.avaluo / 30996.73 / m.valor 
                 and        a0.avaluo / 30996.73 / m.valor <= 0.78 
                then 1 else 0 end) count_ok_h_vig,
       sum(case when p.cod_destino <> 'H'
                 and 0.42 < a0.avaluo / 30996.73 / m.valor 
                 and        a0.avaluo / 30996.73 / m.valor <= 0.78 
                then 1 else 0 end) count_ok_nh_vig,
       sum(case when p.cod_destino = 'H'
                 and 0.42 < a1.avaluo / 30996.73 / m.valor 
                 and        a1.avaluo / 30996.73 / m.valor <= 0.78 
                then 1 else 0 end) count_ok_h_sim,
       sum(case when p.cod_destino <> 'H'
                 and 0.42 < a1.avaluo / 30996.73 / m.valor 
                 and        a1.avaluo / 30996.73 / m.valor <= 0.78 
                then 1 else 0 end) count_ok_nh_sim,
       sum(case when p.cod_destino =  'H' then 1 else 0 end) count_h,
       sum(case when p.cod_destino <> 'H' then 1 else 0 end) count_nh
  from av30_muestras.muestra m
  join av30_proceso.proceso s0
        on s0.simulacion = 10
  join av30_proceso.proceso s1
        on s1.simulacion = 14
  join av30_catastro.predio p 
        on p.id_catastro = s0.id_catastro
       and p.rol = m.rol 
  join av30_simulacion.predio_avaluo a0
        on a0.id_proceso = s0.id 
       and a0.rol = m.rol 
  join av30_simulacion.predio_avaluo a1
        on a1.id_proceso = s1.id 
       and a1.rol = m.rol 
 where m.grupo2 = 'en AH sin FA > 1'
 group by 1) sin_fa on sin_fa.num_pisos = np.num_pisos
  left join (
select coalesce(p.piso_maximo, 1) num_pisos,
       sum(case when p.cod_destino = 'H'
                 and 0.42 < a0.avaluo / 30996.73 / m.valor 
                 and        a0.avaluo / 30996.73 / m.valor <= 0.78 
                then 1 else 0 end) count_ok_h_vig,
       sum(case when p.cod_destino <> 'H'
                 and 0.42 < a0.avaluo / 30996.73 / m.valor 
                 and        a0.avaluo / 30996.73 / m.valor <= 0.78 
                then 1 else 0 end) count_ok_nh_vig,
       sum(case when p.cod_destino = 'H'
                 and 0.42 < a1.avaluo / 30996.73 / m.valor 
                 and        a1.avaluo / 30996.73 / m.valor <= 0.78 
                then 1 else 0 end) count_ok_h_sim,
       sum(case when p.cod_destino <> 'H'
                 and 0.42 < a1.avaluo / 30996.73 / m.valor 
                 and        a1.avaluo / 30996.73 / m.valor <= 0.78 
                then 1 else 0 end) count_ok_nh_sim,
       sum(case when p.cod_destino =  'H' then 1 else 0 end) count_h,
       sum(case when p.cod_destino <> 'H' then 1 else 0 end) count_nh
  from av30_muestras.muestra m
  join av30_proceso.proceso s0
        on s0.simulacion = 10
  join av30_proceso.proceso s1
        on s1.simulacion = 14
  join av30_catastro.predio p 
        on p.id_catastro = s0.id_catastro
       and p.rol = m.rol 
  join av30_simulacion.predio_avaluo a0
        on a0.id_proceso = s0.id 
       and a0.rol = m.rol 
  join av30_simulacion.predio_avaluo a1
        on a1.id_proceso = s1.id 
       and a1.rol = m.rol 
 where m.grupo2 = 'AH descartada'
 group by 1) descar on descar.num_pisos = np.num_pisos
 order by 1;

-- 05/09/2025

create table av30_factor_pisos.muestras_1_2_pisos as
select p.rol,
       p.tipo,
       p.tiene_bien_comun,
       m.valor avaluo_muestra,
       round(a.avaluo / 38362.1) avaluo_simulacion_uf,
       a.avaluo avaluo_simulacion,
       a.avaluo_terreno,
       a.avaluo_bienes_comunes,
       a.avaluo_bienes_comunes_terreno
  from av30_proceso.proceso s
  join av30_catastro.predio p
        on p.id_catastro = s.id_catastro
  join av30_simulacion.predio_avaluo a
        on a.id_proceso = s.id
       and a.rol = p.rol
  join av30_muestras.muestra m
        on m.rol = a.rol
 where s.id = 35322;

delete from av30_factor_pisos.muestras12
 where tiene_bien_comun is null
   and tipo in ('RI', 'RP')
   and avaluo_terreno = 0;

select sum(case when m.avaluo_muestra / 38362.1 / m.valor <= 0.3 then 1 else 0 end) rango_muy_bajo_0,
       sum(case when 0.3  < a.avaluo_muestra / 38362.1 / m.valor and a.avaluo / 38362.1 / m.valor <= 0.42 then 1 else 0 end) rango_bajo_0,
       sum(case when 0.42 < a.avaluo_muestra / 38362.1 / m.valor and a.avaluo / 38362.1 / m.valor <= 0.78 then 1 else 0 end) rango_esperado_0,
       sum(case when 0.78 < a.avaluo_muestra / 38362.1 / m.valor and a.avaluo / 38362.1 / m.valor <= 0.9  then 1 else 0 end) rango_alto_0,
       sum(case when 0.9  < a.avaluo_muestra / 38362.1 / m.valor then 1 else 0 end) rango_muy_alto_0,
       count(*)
 from  av30_factor_pisos.muestras12 m;

select
       sum(case when m.avaluo_simulacion_uf / m.avaluo_muestra <= 0.3 then 1 else 0 end) rango_muy_bajo_0,
       sum(case when 0.3  < m.avaluo_simulacion_uf / m.avaluo_muestra and m.avaluo_simulacion_uf / m.avaluo_muestra <= 0.42 then 1 else 0 end) rango_bajo_0,
       sum(case when 0.42 < m.avaluo_simulacion_uf / m.avaluo_muestra and m.avaluo_simulacion_uf / m.avaluo_muestra <= 0.78 then 1 else 0 end) rango_esperado_0,
       sum(case when 0.78 < m.avaluo_simulacion_uf / m.avaluo_muestra and m.avaluo_simulacion_uf / m.avaluo_muestra <= 0.9  then 1 else 0 end) rango_alto_0,
       sum(case when 0.9  < m.avaluo_simulacion_uf / m.avaluo_muestra then 1 else 0 end) rango_muy_alto_0,
       count(*)
 from  av30_factor_pisos.muestras12 m
where m.calidad = 1;

create table av30_factor_pisos.ah_permanece as 
select v0.cod_comuna,
       v0.cod_ah,
       v0.valor valor0,
       round(v0.valor * ipc.factor_actualizacion) valor0_act,
       v1.valor valor1
  from av30_param_terreno.valor_terreno v0
  join av30_param_terreno.valor_terreno v1
        on v1.id_param = 31878
       and v1.cod_comuna = v0.cod_comuna 
       and v1.cod_ah = v0.cod_ah
  join av30_general.cambio_moneda ipc 
        on ipc.moneda1 = 20221
       and ipc.moneda2 = 20251 
 where v0.id_param = 387
   and abs(round(v0.valor * ipc.factor_actualizacion) - v1.valor) <= 100
;

-- 09/09/2025

select -- s.simulacion,
       -- s.descripcion,
       coalesce(p.piso_maximo, 1) píso_maximo,
       sum(case when a.avaluo / 38362.1 / m.valor <= 0.3 then 1 else 0 end) rango_muy_bajo_0,
       sum(case when 0.3  < a.avaluo / 38362.1 / m.valor and a.avaluo / 38362.1 / m.valor <= 0.42 then 1 else 0 end) rango_bajo_0,
       sum(case when 0.42 < a.avaluo / 38362.1 / m.valor and a.avaluo / 38362.1 / m.valor <= 0.78 then 1 else 0 end) rango_esperado_0,
       sum(case when 0.78 < a.avaluo / 38362.1 / m.valor and a.avaluo / 38362.1 / m.valor <= 0.9  then 1 else 0 end) rango_alto_0,
       sum(case when 0.9  < a.avaluo / 38362.1 / m.valor then 1 else 0 end) rango_muy_alto_0,
       count(*)
  from av30_proceso.proceso s
  join av30_simulacion.predio_avaluo a 
        on a.id_proceso = s.id
  join av30_muestras.muestra m 
        on m.rol = a.rol
  join av30_catastro.predio p 
        on p.id_catastro = 12
       and p.rol = m.rol
 where s.simulacion = 17
 group by 1
 order by 1;

 -- 10/09/2025

create table av30_factor_pisos.muestra as
select p.rol,
       p.tipo,
       p.cod_comuna,
       p.tiene_bien_comun,
       p.piso_maximo,
       m.valor avaluo_muestra_uf
  from av30_muestras.muestra m
  join av30_catastro.predio p
        on p.id_catastro = 12
       and p.rol = m.rol
 where m.sin_valor_terreno is null
   and m.bc_sin_valor_terreno is null;
   
alter table av30_factor_pisos.muestra add primary key (rol);

alter table av30_factor_pisos.muestra add cod_ah varchar(6);
alter table av30_factor_pisos.muestra add cod_clase varchar(5);
alter table av30_factor_pisos.muestra add calidad int;

-- areas homogeneas de predios individuales
update av30_factor_pisos.muestra m 
   set m.cod_ah = (select min(l.cod_ah)
                     from av30_proceso.proceso s 
                     join av30_simulacion.linea l
                           on l.id_proceso = s.id 
                          and l.rol = m.rol
                          and l.tipo_terreno = 1
                    where s.simulacion = 20)
 where coalesce(m.tiene_bien_comun, 0) = 0
   and m.cod_ah is null;

-- pendiente: areas homogeneas de padres y de copropiedades

-- clase de predios individuales y copropiedades (se aplica a clases B, C, K, G, E)
update av30_factor_pisos.muestra m 
   set m.cod_clase = 'B'
 where m.cod_clase is null
   and m.tipo <> 'RP'
   and exists (select 1
                 from av30_catastro.linea l
                where l.id_catastro = 12 
                  and l.rol = m.rol
                  and l.tipo_construccion = 1
                  and l.cod_clase = 'B');

-- calidad de predios individuales y copropiedades
update av30_factor_pisos.muestra m 
   set m.calidad = (select min(l.calidad)
                      from av30_catastro.linea l
                     where l.id_catastro = 12 
                       and l.rol = m.rol
                       and l.tipo_construccion = 1
                       and l.cod_clase = m.cod_clase)
 where m.calidad is null
   and m.tipo <> 'RP'
   and m.cod_clase is not null;

-- clase de predios padres (se aplica a clases B, C, K, G, E)
update av30_factor_pisos.muestra m 
   set m.cod_clase = 'B'
 where m.cod_clase is null
   and m.tipo = 'RP'
   and exists (select 1
                 from av30_catastro.predio h
                 join av30_catastro.linea l
                   on l.id_catastro = 12
                  and l.rol = h.rol
                  and l.tipo_construccion = 1
                  and l.cod_clase = 'B'
                where h.id_catastro = 12
                  and h.rol_padre = m.rol
                  and h.tipo = 'PA'); 

-- calidad de predios padres
update av30_factor_pisos.muestra m 
   set m.calidad = (select min(l.calidad)
                      from av30_catastro.predio h
                      join av30_catastro.linea l
                        on l.id_catastro = 12
                       and l.rol = h.rol
                       and l.tipo_construccion = 1
                       and l.cod_clase = m.cod_clase
                     where h.id_catastro = 12
                       and h.rol_padre = m.rol
                       and h.tipo = 'PA') 
 where m.calidad is null
   and m.tipo = 'RP'
   and m.cod_clase is not null;

select m.calidad,
       sum(case when a.avaluo / 38362.1 / m.avaluo_muestra_uf  <= 0.3 then 1 else 0 end) rango_muy_bajo_0,
       sum(case when 0.3  < a.avaluo / 38362.1 / m.avaluo_muestra_uf and a.avaluo / 38362.1 / m.avaluo_muestra_uf <= 0.42 then 1 else 0 end) rango_bajo_0,
       sum(case when 0.42 < a.avaluo / 38362.1 / m.avaluo_muestra_uf and a.avaluo / 38362.1 / m.avaluo_muestra_uf <= 0.78 then 1 else 0 end) rango_esperado_0,
       sum(case when 0.78 < a.avaluo / 38362.1 / m.avaluo_muestra_uf and a.avaluo / 38362.1 / m.avaluo_muestra_uf <= 0.9  then 1 else 0 end) rango_alto_0,
       sum(case when 0.9  < a.avaluo / 38362.1 / m.avaluo_muestra_uf then 1 else 0 end) rango_muy_alto_0,
       count(*)
  from av30_proceso.proceso s
  join av30_simulacion.predio_avaluo a 
        on a.id_proceso = s.id
  join av30_factor_pisos.muestra m 
        on m.rol = a.rol
 where s.simulacion = 22
   and coalesce(m.piso_maximo, 1) = 0
   and m.cod_clase = 'B'
 group by 1
 order by 1;

-- 11/09/2025

alter table av30_factor_pisos.muestra add num_lineas_construccion int;

update av30_factor_pisos.muestra m 
   set m.num_lineas_construccion = (select count(*)
                                      from av30_catastro.linea l 
                                     where l.id_catastro = 12
                                       and l.rol = m.rol 
                                       and l.tipo_construccion = 1);

update av30_factor_pisos.muestra
   set piso_maximo = null
 where num_lineas_construccion = 0
   and piso_maximo is not null
   and tiene_bien_comun is null;

select -- s.simulacion,
       -- s.descripcion,
       m.piso_maximo,
       sum(case when a.avaluo / 38362.1 / m.avaluo_muestra_uf  <= 0.3 then 1 else 0 end) rango_muy_bajo,
       sum(case when 0.3  < a.avaluo / 38362.1 / m.avaluo_muestra_uf and a.avaluo / 38362.1 / m.avaluo_muestra_uf <= 0.42 then 1 else 0 end) rango_bajo,
       sum(case when 0.42 < a.avaluo / 38362.1 / m.avaluo_muestra_uf and a.avaluo / 38362.1 / m.avaluo_muestra_uf <= 0.78 then 1 else 0 end) rango_esperado,
       sum(case when 0.78 < a.avaluo / 38362.1 / m.avaluo_muestra_uf and a.avaluo / 38362.1 / m.avaluo_muestra_uf <= 0.9  then 1 else 0 end) rango_alto,
       sum(case when 0.9  < a.avaluo / 38362.1 / m.avaluo_muestra_uf then 1 else 0 end) rango_muy_alto,
       count(*),
       sum(case when 0.42 < a.avaluo / 38362.1 / m.avaluo_muestra_uf and a.avaluo / 38362.1 / m.avaluo_muestra_uf <= 0.78 then a.avaluo / 38362.1 / m.avaluo_muestra_uf else 0 end) 
       / sum(case when 0.42 < a.avaluo / 38362.1 / m.avaluo_muestra_uf and a.avaluo / 38362.1 / m.avaluo_muestra_uf <= 0.78 then 1 else 0 end) avg_rango_esperado
  from av30_proceso.proceso s
  join av30_simulacion.predio_avaluo a 
        on a.id_proceso = s.id
  join av30_factor_pisos.muestra m 
        on m.rol = a.rol
  join av30_catastro.predio p 
        on p.id_catastro = 12
       and p.rol = m.rol
 where s.simulacion = 22
 group by 1
 order by 1;

select m.calidad,
       sum(case when a.avaluo / 38362.1 / m.avaluo_muestra_uf  <= 0.3 then 1 else 0 end) rango_muy_bajo_0,
       sum(case when 0.3  < a.avaluo / 38362.1 / m.avaluo_muestra_uf and a.avaluo / 38362.1 / m.avaluo_muestra_uf <= 0.42 then 1 else 0 end) rango_bajo_0,
       sum(case when 0.42 < a.avaluo / 38362.1 / m.avaluo_muestra_uf and a.avaluo / 38362.1 / m.avaluo_muestra_uf <= 0.78 then 1 else 0 end) rango_esperado_0,
       sum(case when 0.78 < a.avaluo / 38362.1 / m.avaluo_muestra_uf and a.avaluo / 38362.1 / m.avaluo_muestra_uf <= 0.9  then 1 else 0 end) rango_alto_0,
       sum(case when 0.9  < a.avaluo / 38362.1 / m.avaluo_muestra_uf then 1 else 0 end) rango_muy_alto_0,
       count(*)
  from av30_proceso.proceso s
  join av30_simulacion.predio_avaluo a 
        on a.id_proceso = s.id
  join av30_factor_pisos.muestra m 
        on m.rol = a.rol
 where s.simulacion = 22
   and m.piso_maximo >= 0 -- o =0, =1, etc.
   and m.cod_clase = 'B'  -- o C, K, G, E
 group by 1
 order by 1;

-- 12/09/2025

update av30_factor_pisos.muestra m
  join av30_catastro.linea l
        on l.id_catastro = 12
       and l.rol = m.rol
       and l.tipo_construccion = 1
   set m.cod_clase = l.cod_clase,
       m.calidad = l.calidad
 where m.cod_clase is null
   and m.num_lineas_construccion = 1;

update av30_factor_pisos.muestra m 
   set m.cod_ah = (select min(l.cod_ah)
                     from av30_proceso.proceso s 
                     join av30_simulacion.linea l
                           on l.id_proceso = s.id 
                          and l.rol = m.rol
                          and l.tipo_terreno = 1
                    where s.simulacion = 22)
 where coalesce(m.tiene_bien_comun, 0) = 0
   and m.cod_ah is null;

update av30_factor_pisos.muestra m 
   set m.cod_ah = (select min(l.cod_ah)
                     from av30_catastro.bien_comun bc 
                     join av30_proceso.proceso s 
                           on s.simulacion = 22
                     join av30_catastro.predio b 
                           on b.id_catastro = 12
                          and b.rol = bc.rol_bien_comun
                          and b.tipo = 'BC' 
                     join av30_simulacion.linea l
                           on l.id_proceso = s.id 
                          and l.rol = b.rol
                          and l.tipo_terreno = 1
                    where bc.id_catastro = 12
                      and bc.rol_predio = m.rol)
 where m.tiene_bien_comun = 1
   and m.cod_ah is null;

select m.rol,
       mm.tipo_muestra,
       case m.tipo when 'RP' then 'padre' else 'individual' end as tipo,
       m.cod_comuna,
       c.nombre as comuna,
       c.cod_direccion_regional,
       coalesce(m.cod_ah, '') as cod_ah,
       coalesce(m.tiene_bien_comun, 0) as tiene_bien_comun,
       coalesce(m.piso_maximo, '') as piso_maximo,
       coalesce(m.cod_clase, '') as cod_clase,
       coalesce(m.calidad, '') as calidad,
       m.avaluo_muestra_uf 
  from av30_factor_pisos.muestra m
  join av30_muestras.muestra mm 
        on mm.rol = m.rol
  join av30_general.comuna c 
        on c.codigo = m.cod_comuna
  into outfile 'E:/mysql-8.0.43-winx64/load/muestras.csv' 
fields terminated by ';' 
 lines terminated by '\n';

alter table av30_muestras.muestra add sin_valor_terreno int;
alter table av30_muestras.muestra add bc_sin_valor_terreno int;

update av30_muestras.muestra m
  join av30_proceso.proceso s
        on s.simulacion = 17
  join av30_catastro.predio p 
        on p.id_catastro = s.id_catastro
       and p.rol = m.rol 
       and coalesce(p.tiene_bien_comun, 0) = 0 
  join av30_simulacion.predio_avaluo a 
        on a.id_proceso = s.id
       and a.rol = m.rol 
       and coalesce(a.avaluo_terreno, 0) = 0
   set m.sin_valor_terreno = 1;

update av30_muestras.muestra m
  join av30_catastro.predio p 
        on p.id_catastro = 12
       and p.rol = m.rol 
       and p.tiene_bien_comun = 1
   set m.bc_sin_valor_terreno = 1
 where exists (
select 1
  from av30_catastro.bien_comun bc 
  join av30_proceso.proceso s
        on s.simulacion = 17
  join av30_simulacion.predio_avaluo a 
        on a.id_proceso = s.id 
       and a.rol = bc.rol_bien_comun
       and a.avaluo_terreno = 0
 where bc.id_catastro = 12
   and bc.rol_predio = m.rol
 );

insert into av30_simulacion.cp_conjunto_predios(
    id_catastro,
    descripcion
) values (
    12,
    'muestras para coef altura construccion'
);

insert into av30_simulacion.cp_conjunto_predios(
    id_catastro,
    descripcion
) values (
    12,
    'muestras para coef altura construccion con valor terreno'
);

insert into av30_simulacion.cp_predio(
    id_conjunto_predios,
    rol
)
select 88,
       rol 
  from av30_muestras.muestra;

insert into av30_simulacion.cp_predio(
    id_conjunto_predios,
    rol
)
select 89,
       rol 
  from av30_muestras.muestra
 where sin_valor_terreno is null 
   and bc_sin_valor_terreno is null;

insert into av30_proceso.param_compuesto(
    nombre,
    fecha_creacion,
    eac,
    activo,
    descripcion
) values (
    'factor_pisos',
    now(),
    '19',
    1,
    '1.67 para hormigon, 6+ pisos'
);

insert into av30_param_construccion.factor_pisos(
    id_param,
    cod_clase,
    calidad,
    piso_desde,
    factor
) values (
    35680,
    'B',
    1, -- se repite para calidades 2..5
    6,
    1.67
);

-- 15/09/2025

-- crea bienes comunes asociados a muestras
create table av30_factor_pisos.bien_comun as
select distinct b.rol
  from av30_muestras.muestra m
  join av30_catastro.predio p
        on p.id_catastro = 12
       and p.rol = m.rol
       and p.tiene_bien_comun = 1
  join av30_catastro.bien_comun bc 
        on bc.id_catastro = 12
       and bc.rol_predio = m.rol 
  join av30_catastro.predio b
        on b.id_catastro = 12
       and b.rol = bc.rol_bien_comun 
       and b.tipo = 'BC';

alter table av30_factor_pisos.bien_comun add primary key(rol);
alter table av30_factor_pisos.bien_comun add calidad int;

create table av30_factor_pisos.bc_calidad_superficie as
select b.rol,
       l.calidad,
       count(*) num_lineas,
       sum(l.superficie) superficie
  from av30_factor_pisos.bien_comun b
  join av30_catastro.bien_comun bc
        on bc.id_catastro = 12
       and bc.rol_bien_comun = b.rol 
  join av30_catastro.predio p
        on p.id_catastro = 12
       and p.rol = bc.rol_predio
       and p.tiene_bien_comun = 1
  join av30_catastro.linea l
        on l.id_catastro = 12
       and l.rol = p.rol 
       and l.tipo_construccion = 1
       and coalesce(l.cod_condicion, '_') not in ('PC', 'PZ', 'SB', 'SC')
 group by 1, 2; 

alter table av30_factor_pisos.bc_calidad_superficie add index idx_cs(rol);

update av30_factor_pisos.bien_comun bc
   set calidad = (
select cmax.calidad
  from av30_factor_pisos.bc_calidad_superficie cmax
  left join av30_factor_pisos.bc_calidad_superficie b0
        on b0.rol = cmax.rol 
       and (b0.superficie > cmax.superficie or (b0.superficie = cmax.superficie and b0.calidad < cmax.calidad))
 where cmax.rol = bc.rol
   and b0.rol is null);
   
alter table av30_factor_pisos.muestra add calidad_bc int;

create table av30_factor_pisos.m_calidad_superficie as
select m.rol,
       cs.calidad,
       count(*) num_bc,
       sum(bc.factor_prorrateo * cs.superficie) superficie
  from av30_factor_pisos.muestra m
  join av30_catastro.bien_comun bc
        on bc.id_catastro = 12
       and bc.rol_predio = m.rol
  join av30_catastro.predio b 
        on b.id_catastro = 12
       and b.rol = bc.rol_bien_comun 
       and b.tipo = 'BC'
  join av30_factor_pisos.bc_calidad_superficie cs
        on cs.rol = bc.rol_bien_comun 
 where m.tiene_bien_comun = 1
 group by 1, 2;

rename table av30_factor_pisos.bc_calidad_superficie to av30_factor_pisos.calidad_superficie_bc;
rename table av30_factor_pisos.m_calidad_superficie to av30_factor_pisos.calidad_superficie_m;

alter table av30_factor_pisos.calidad_superficie_m add index idx_csm(rol);

update av30_factor_pisos.muestra m
   set m.calidad_bc = (
select mm.calidad
  from av30_factor_pisos.calidad_superficie_m mm
  left join av30_factor_pisos.calidad_superficie_m m0
        on m0.rol = mm.rol 
       and (m0.superficie > mm.superficie or (m0.superficie = mm.superficie and m0.calidad < mm.calidad))
 where mm.rol = m.rol
   and m0.rol is null)
 where m.tiene_bien_comun = 1;

-- 16/09/2025

IF ( 'avalúo simulación vs muestra'n <= ( 0.5 * 'factor seguridad en avalúo'p ) )
    RETURN '< 0,5'
ELSE 
IF ( ( ( 0.5 * 'factor seguridad en avalúo'p ) < 'avalúo simulación vs muestra'n ) AND 
     ('avalúo simulación vs muestra'n <= ( 0.7 * 'factor seguridad en avalúo'p ) ) )
    RETURN '0,5 - 0,7'
ELSE 
IF ( ( ( 0.7 * 'factor seguridad en avalúo'p ) < 'avalúo simulación vs muestra'n ) AND 
     ('avalúo simulación vs muestra'n <= ( 1.3 * 'factor seguridad en avalúo'p ) ) )
    RETURN '0,7 - 1,3'
ELSE 
IF ( ( ( 1.3 * 'factor seguridad en avalúo'p ) < 'avalúo simulación vs muestra'n ) AND 
     ('avalúo simulación vs muestra'n <= ( 1.5 * 'factor seguridad en avalúo'p ) ) )
    RETURN '1,3 - 1,5'
ELSE '> 1,5' 

-- 22/09/2025

IF ( 'avalúo simulación v/s muestra'n <= ( 0.1 * 'factor seguridad en avalúo'p ) )
    RETURN '< 0.1'
ELSE (
IF ( 'avalúo simulación v/s muestra'n <= ( 0.2 * 'factor seguridad en avalúo'p ) )
    RETURN '0.1 - 0.2'
ELSE (
IF ( 'avalúo simulación v/s muestra'n <= ( 0.4 * 'factor seguridad en avalúo'p ) )
    RETURN '0.2 - 0.4'
ELSE (
IF ( 'avalúo simulación v/s muestra'n <= ( 0.8 * 'factor seguridad en avalúo'p ) )
    RETURN '0.4 - 0.8'
ELSE (
IF ( 'avalúo simulación v/s muestra'n <= ( 0.9 * 'factor seguridad en avalúo'p ) )
    RETURN '0.8 - 0.9'
ELSE (
IF ( 'avalúo simulación v/s muestra'n <= ( 1.0 * 'factor seguridad en avalúo'p ) )
    RETURN '0.9 - 1.0'
ELSE (
IF ( 'avalúo simulación v/s muestra'n <= ( 1.1 * 'factor seguridad en avalúo'p ) )
    RETURN '1.0 - 1.1'
ELSE (
IF ( 'avalúo simulación v/s muestra'n <= ( 1.2 * 'factor seguridad en avalúo'p ) )
    RETURN '1.1 - 1.2'
ELSE (
IF ( 'avalúo simulación v/s muestra'n <= ( 1.3 * 'factor seguridad en avalúo'p ) )
    RETURN '1.2 - 1.3'
ELSE (
IF ( 'avalúo simulación v/s muestra'n <= ( 1.4 * 'factor seguridad en avalúo'p ) )
    RETURN '1.3 - 1.4'
ELSE (
IF ( 'avalúo simulación v/s muestra'n <= ( 1.5 * 'factor seguridad en avalúo'p ) )
    RETURN '1.4 - 1.5'
ELSE (
IF ( 'avalúo simulación v/s muestra'n <= ( 1.6 * 'factor seguridad en avalúo'p ) )
    RETURN '1.5 - 1.6'
ELSE (
IF ( 'avalúo simulación v/s muestra'n <= ( 1.7 * 'factor seguridad en avalúo'p ) )
    RETURN '1.6 - 1.7'
ELSE (
IF ( 'avalúo simulación v/s muestra'n <= ( 1.8 * 'factor seguridad en avalúo'p ) )
    RETURN '1.7 - 1.8'
ELSE (
IF ( 'avalúo simulación v/s muestra'n <= ( 1.9 * 'factor seguridad en avalúo'p ) )
    RETURN '1.8 - 1.9'
ELSE (
IF ( 'avalúo simulación v/s muestra'n <= ( 2.0 * 'factor seguridad en avalúo'p ) )
    RETURN '1.9 - 2.0'
    ELSE '> 2' 
)))))))))))))))

-- 29/09 

-- trabajando en lo que sigue...
alter table av30_muestras.muestra add sin_valor_terreno int;
alter table av30_muestras.muestra add bc_sin_valor_terreno int;
alter table av30_muestras.muestra add hijos_sin_valor_terreno int;

insert into av30_simulacion.cp_conjunto_predios( -- genero conjunto 337
    id_catastro,
    descripcion
)
select id,
      'muestras para CCA, 20/10/2025'
  from av30_catastro.catastro c
 where c.eac = '19'
   and c.activo = 1;

-- copiar todas las muestras a cp 337
insert into av30_simulacion.cp_predio(
    id_conjunto_predios,
    rol
)
select 337,
       rol 
  from av30_muestras.muestra;


call avaluo30.completa_conjunto_predios(90); -- genera sim 32

update av30_muestras.muestra m
  join av30_proceso.proceso s
        on s.simulacion = 1030
  join av30_catastro.predio p 
        on p.id_catastro = s.id_catastro
       and p.rol = m.rol 
       and coalesce(p.tiene_bien_comun, 0) = 0 
  join av30_simulacion.predio_avaluo a 
        on a.id_proceso = s.id
       and a.rol = m.rol 
       and coalesce(a.avaluo_terreno, 0) = 0
   set m.sin_valor_terreno = 1;

update av30_muestras.muestra m
  join av30_catastro.predio p 
        on p.id_catastro = 14
       and p.rol = m.rol 
       and p.tiene_bien_comun = 1
   set m.bc_sin_valor_terreno = 1
 where exists (
select 1
  from av30_catastro.bien_comun bc 
  join av30_proceso.proceso s
        on s.simulacion = 1030
  join av30_simulacion.predio_avaluo a 
        on a.id_proceso = s.id 
       and a.rol = bc.rol_bien_comun
       and a.avaluo_terreno = 0
 where bc.id_catastro = 14
   and bc.rol_predio = m.rol
 );

update av30_muestras.muestra m
  join av30_catastro.predio p 
        on p.id_catastro = 14
       and p.rol = m.rol 
       and p.tipo = 'PA'
   set m.hijos_sin_valor_terreno = 1
 where exists (
select 1
  from av30_catastro.predio h
  join av30_proceso.proceso s
        on s.simulacion = 1030
  join av30_simulacion.linea_avaluo a 
        on a.id_proceso = s.id 
       and a.rol = h.rol
       and a.tipo_terreno = 1
       and a.avaluo = 0
 where h.id_catastro = 14
   and h.rol_padre = m.rol
 );

insert into av30_simulacion.cp_conjunto_predios( -- genera cp 91
    id_catastro,
    descripcion
) values (
    12,
    'muestras para coef altura construccion con valor terreno'
);

-- se genera una simulacion para cp 90

/*
insert into av30_simulacion.cp_predio(
    id_conjunto_predios,
    rol
)
select 89,
       rol 
  from av30_muestras.muestra
 where sin_valor_terreno is null 
   and bc_sin_valor_terreno is null;
*/

insert into av30_simulacion.cp_predio(
    id_conjunto_predios,
    rol
)
select 91,
       cp.rol 
  from av30_simulacion.cp_predio cp
  left join av30_muestras.muestra m
        on m.rol = cp.rol 
       and (m.sin_valor_terreno is not null or m.bc_sin_valor_terreno is not null)
 where cp.id_conjunto_predios = 90
   and m.rol is null;
