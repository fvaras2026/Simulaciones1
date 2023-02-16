-- avaluo exento por simulacion
select id_simulacion,
       count(*),
       sum(p.avaluo_total) avaluo,
       sum(p.avaluo_exento) avaluo_exento
  from sim_predio p
 where p.ano_vigencia_desde < 2022
   and p.tipo not in ('BC', 'PA')
 group by id_simulacion
 order by 1;

-- avaluo total por simulacion, sin diferencias anteriores
select id_simulacion,
       count(*),
       sum(p.avaluo_total) avaluo,
       sum(p.avaluo_exento) avaluo_exento
  from sim_predio p
  left join diferencia d
        on d.rol = p.rol
       and d.dif_terreno + dif_construccion + dif_predio > 0
 where p.ano_vigencia_desde < 2022
   and p.tipo not in ('BC', 'PA')
   and d.rol is null
 group by id_simulacion
 order by 1;

select *
  from v_dif_exencion_200
  into outfile 'export/resumen/dif_exencion_200.csv' 
       fields optionally enclosed by '"' terminated by ';' 
       lines terminated by '\n';

select *
  from v_dif_exencion_iquique_200
  into outfile 'export/resumen/dif_exencion_iquique_200.csv' 
       fields optionally enclosed by '"' terminated by ';' 
       lines terminated by '\n';

select pi.rol,
       pi.tipo tipo_i,
       pa.tipo tipo_a,
       pi.cod_destino destino_i,
       pa.cod_destino destino_a,
       pi.superficie superficie_i,
       pa.superficie superficie_a,
       pi.ano_vigencia_desde ano_vigencia_desde_i,
       pa.ano_vigencia_desde ano_vigencia_desde_a,
       pi.ano_vigencia_hasta ano_vigencia_hasta_i,
       pa.ano_vigencia_hasta ano_vigencia_hasta_a,
       pi.piso_maximo piso_maximo_i,
       pa.piso_maximo piso_maximo_a,
       pi.factor_exencion factor_exencion_i,
       pa.factor_exencion factor_exencion_a,
       pi.cod_exencion cod_exencion_i,
       pa.cod_exencion cod_exencion_a,
       pi.tasa_menor_anterior tasa_menor_anterior_i,
       pa.tasa_menor_anterior tasa_menor_anterior_a,
       pi.tasa_mayor_anterior tasa_mayor_anterior_i,
       pa.tasa_mayor_anterior tasa_mayor_anterior_a,
       pi.tasa_menor tasa_menor_i,
       pa.tasa_menor tasa_menor_a,
       pi.tasa_mayor tasa_mayor_i,
       pa.tasa_mayor tasa_mayor_a,
       pi.avaluo_total_anterior avaluo_total_anterior_i,
       pa.avaluo_total_anterior avaluo_total_anterior_a,
       pi.avaluo_exento_anterior avaluo_exento_anterior_i,
       pa.avaluo_exento_anterior avaluo_exento_anterior_a,
       pi.avaluo_exento_comuna_anterior avaluo_exento_comuna_anterior_i,
       pa.avaluo_exento_comuna_anterior avaluo_exento_comuna_anterior_a,
       pi.avaluo_exento_factor_anterior avaluo_exento_factor_anterior_i,
       pa.avaluo_exento_factor_anterior avaluo_exento_factor_anterior_a,
       pi.avaluo_exento_partes_anterior avaluo_exento_partes_anterior_i,
       pa.avaluo_exento_partes_anterior avaluo_exento_partes_anterior_a,
       pi.avaluo_exento_habita_anterior avaluo_exento_habita_anterior_i,
       pa.avaluo_exento_habita_anterior avaluo_exento_habita_anterior_a,
       pi.avaluo_exento_anterior_ajustado avaluo_exento_anterior_ajustado_i,
       pa.avaluo_exento_anterior_ajustado avaluo_exento_anterior_ajustado_a,
       pi.avaluo_lineas_terreno avaluo_terreno_i,
       pa.avaluo_lineas_terreno avaluo_terreno_a,
       pi.avaluo_lineas_construccion avaluo_construccion_i,
       pa.avaluo_lineas_construccion avaluo_construccion_a,
       pi.avaluo_global avaluo_global_i,
       pa.avaluo_global avaluo_global_a,
       pi.factor_avaluo_global factor_avaluo_global_i,
       pa.factor_avaluo_global factor_avaluo_global_a,
       pi.avaluo_partes avaluo_partes_i,
       pa.avaluo_partes avaluo_partes_a,
       pi.avaluo_bienes_comunes avaluo_bienes_comunes_i,
       pa.avaluo_bienes_comunes avaluo_bienes_comunes_a,
       pi.avaluo_total avaluo_total_i,
       pa.avaluo_total avaluo_total_a,
       pi.avaluo_exento_comuna avaluo_exento_comuna_i,
       pa.avaluo_exento_comuna avaluo_exento_comuna_a,
       pi.avaluo_exento_factor avaluo_exento_factor_i,
       pa.avaluo_exento_factor avaluo_exento_factor_a,
       pi.avaluo_exento_partes avaluo_exento_partes_i,
       pa.avaluo_exento_partes avaluo_exento_partes_a,
       pi.avaluo_exento_habitacional avaluo_exento_habitacional_i,
       pa.avaluo_exento_habitacional avaluo_exento_habitacional_a,
       pi.avaluo_exento avaluo_exento_i,
       pa.avaluo_exento avaluo_exento_a,
       pi.avaluo_afecto avaluo_afecto_i,
       pa.avaluo_afecto avaluo_afecto_a,
       pi.afecto afecto_i,
       pa.afecto afecto_a
  from sim_predio pa
  join sim_predio pi
        on pi.id_simulacion = 34
       and pi.cod_comuna = '13101'
       and pi.rol = pa.rol
 where pa.id_simulacion = 37
   and pa.cod_comuna = '13101'
   and (pa.avaluo_exento > 0 or pi.avaluo_exento > 0);
   
select pa.rol,
       pa.tipo tipo,
       pa.cod_destino destino,
       pi.avaluo_total avaluo_total_i,
       pa.avaluo_total avaluo_total_a,
       pi.avaluo_exento avaluo_exento_i,
       pa.avaluo_exento avaluo_exento_a,
       abs(
         (pi.avaluo_total - pi.avaluo_exento)
       - (pa.avaluo_total - pa.avaluo_exento))
       as dif
  from sim_predio pa
  join sim_predio pi
        on pi.id_simulacion = 34
       and pi.cod_comuna = '13101'
       and pi.rol = pa.rol
 where pa.id_simulacion = 37
   and pa.cod_comuna = '13101'
   and (pa.avaluo_exento > 0 or pi.avaluo_exento > 0)
 order by abs(
         (pi.avaluo_total - pi.avaluo_exento)
       - (pa.avaluo_total - pa.avaluo_exento)) desc
 limit 1000;

-- valores globales exentos
select p.id_simulacion,
       sum(p.avaluo_exento)
  from sim_predio p
 where p.id_simulacion in (43, 44)
   and p.tipo not in ('BC', 'PA')
   and p.ano_vigencia_desde < 2022 -- eac.ano
 group by p.id_simulacion
 order by 1;

-- valores globales exentos, sin considerar predios con diferencias
select p.id_simulacion,
       sum(p.avaluo_exento)
  from sim_predio p
  left join diferencia d
        on d.rol = p.rol
 where p.id_simulacion in (43, 44)
   and p.tipo not in ('BC', 'PA')
   and p.ano_vigencia_desde < 2022 -- eac.ano
   and d.rol is null
 group by p.id_simulacion
 order by 1;

select c.nombre_comuna,
       substr(a.rol_actual, 6, 5) manzana,
       substr(a.rol_actual, 11, 5) predio,
       a.rol,
       case 
           when a.tipo = 'BC' then 'bien comun' 
           when a.tiene_bien_comun = 1 then 'copropiedad' 
           when a.tipo = 'PA' then 'parte' 
           when a.tipo = 'RI' then 'individual' 
           when a.tipo = 'RP' then 'compuesto' 
           else a.tipo
       end tipo,
       a.cod_destino,
       a.avaluo_total av_total_a,
       i.avaluo_total av_total_i,
       coalesce(a.avaluo_total, 0) - coalesce(i.avaluo_total, 0) dif_av_total,
       s.tasa_menor,
       s.tasa_mayor,
       s.avaluo_cambio_tasa,
       s.avaluo_exento_hab,
       a.cod_exencion1,
       a.ano_exencion1,
       a.factor_exencion1 factor_exencion1,
       a.cod_exencion2,
       a.ano_exencion2,
       a.factor_exencion2,
       a.cod_exencion_particular,
       a.factor_exencion_particular,
       a.cod_exencion,
       a.factor_exencion factor_exencion_a,
       i.factor_exencion factor_exencion_i,
       t.tasa tasa_exencion_comuna,
       a.avaluo_exento_partes,
       0 avaluo_exento_calculado,
       a.avaluo_exento av_exento_a,
       i.avaluo_exento av_exento_i,
       coalesce(a.avaluo_exento, 0) - coalesce(i.avaluo_exento, 0) dif_av_exento
  from sim_predio a
  join sim_predio i
        on i.id_simulacion = 43
       and i.rol = a.rol
  join simulacion s
        on s.id = a.id_simulacion
  left join comuna c
        on c.cod_comuna = a.cod_comuna
  left join tasa_comuna t
        on t.id_simulacion = a.id_simulacion
       and t.cod_comuna = a.cod_comuna
  left join diferencia d on d.rol = a.rol 
 where a.id_simulacion = 44
   and a.ano_vigencia_desde < 2022 -- eac.ano
   and a.tipo not in ('BC', 'PA')
   and coalesce(a.avaluo_exento, 0) != coalesce(i.avaluo_exento, 0)
   and d.rol is null
 order by abs(coalesce(a.avaluo_exento, 0) - coalesce(i.avaluo_exento, 0)) desc
 limit 200
  into outfile 'export/resumen/dif_exencion_200.csv' 
       fields optionally enclosed by '"' terminated by ';' 
       lines terminated by '\n';

select c.nombre_comuna,
       substr(a.rol_actual, 6, 5) manzana,
       substr(a.rol_actual, 11, 5) predio,
       a.rol,
       case 
           when a.tipo = 'BC' then 'bien comun' 
           when a.tiene_bien_comun = 1 then 'copropiedad' 
           when a.tipo = 'PA' then 'parte' 
           when a.tipo = 'RI' then 'individual' 
           when a.tipo = 'RP' then 'compuesto' 
           else a.tipo
       end tipo,
       a.cod_destino,
       a.avaluo_total av_total_a,
       i.avaluo_total av_total_i,
       coalesce(a.avaluo_total, 0) - coalesce(i.avaluo_total, 0) dif_av_total,
       s.tasa_menor,
       s.tasa_mayor,
       s.avaluo_cambio_tasa,
       s.avaluo_exento_hab,
       t.tasa tasa_exencion_comuna,
       a.avaluo_exento_partes,
       0 avaluo_exento_calculado,
       a.avaluo_exento av_exento_a,
       i.avaluo_exento av_exento_i,
       coalesce(a.avaluo_exento, 0) - coalesce(i.avaluo_exento, 0) dif_av_exento
  from sim_predio a
  join sim_predio i
        on i.id_simulacion = 43
       and i.rol = a.rol
  join simulacion s
        on s.id = a.id_simulacion
  left join comuna c
        on c.cod_comuna = a.cod_comuna
  left join tasa_comuna t
        on t.id_simulacion = a.id_simulacion
       and t.cod_comuna = a.cod_comuna
  left join diferencia d on d.rol = a.rol 
 where a.cod_comuna = '01201'
   and a.id_simulacion = 44
   and a.ano_vigencia_desde < 2022 -- eac.ano
   and a.tipo not in ('BC', 'PA')
   and coalesce(a.avaluo_exento, 0) != coalesce(i.avaluo_exento, 0)
   and d.rol is null
 order by a.rol
 limit 1000
  into outfile 'export/resumen/dif_exencion_1000.csv' 
       fields optionally enclosed by '"' terminated by ';' 
       lines terminated by '\n';
