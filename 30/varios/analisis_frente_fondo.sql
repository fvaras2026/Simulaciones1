/*
mayo 2024: se pide analizar impacto de eliminar coef frente fondo
           en reavalúo no agrícola 2022, sim 98

pasos:
1. se carga sim 98 desde archivos de datos
2. se determina líneas con coef frente fondo < 1 -> conjunto inicial de análisis
3. se replica cálculo de avalúo de predios a partir de avalúo de líneas
4. se realiza cálculo de avalúo sin coef frente fondo
5. se determina impacto en avalúo
6. se replica cálculo de avalúo exento
7. se realiza cálculo de avalúo exento sin coef frente fondo
8. se determina impacto en avalúo exento
9. se replica cálculo de contribuciones
10. se realiza cálculo de contribuciones sin coef frente fondo, cuota 1
11. se determina impacto en contribuciones, cuota 1
*/

-- analisis sensibilidad eliminacion frente fondo
create table avaluo30.linea_sin_ff as
select p.rol,
       p.tipo as tipo_predio,
       l.num_linea,
       lt.factor_excepcion,
       lt.factor_frente_fondo,
       lt.factor_superficie,
       l.superficie,
       la.avaluo 
  from av30_proceso.proceso s 
  join av30_catastro.predio p
        on p.id_catastro = s.id_catastro
  join av30_catastro.linea l 
        on l.id_catastro = s.id_catastro
       and l.tipo_terreno = 1
       and l.rol = p.rol
  join av30_simulacion.linea_terreno lt
        on lt.id_proceso = s.id
       and lt.rol = p.rol
       and lt.num_linea = l.num_linea
       and lt.factor_frente_fondo != 1
       and lt.factor_excepcion <= 1
       and lt.factor_frente_fondo < lt.factor_excepcion / lt.factor_superficie
  join av30_simulacion.linea_avaluo la
        on la.id_proceso = s.id
       and la.rol = p.rol
       and la.tipo_terreno = 1
       and la.num_linea = l.num_linea
 where s.id = 360;

alter table avaluo30.linea_sin_ff add primary key(rol, num_linea);
alter table avaluo30.linea_sin_ff add avaluo_sin_ff decimal(20,0);

update avaluo30.linea_sin_ff 
   set avaluo_sin_ff = avaluo / factor_frente_fondo
 where tipo_predio != 'RP';

create table avaluo30.predio_sin_ff as
select p.rol,
       p.tipo,
       p.cod_comuna as cod_comuna_actual,
       p.cod_destino as cod_destino_predio,
       a.avaluo,
       e.avaluo_exento,
       sum(l.avaluo_sin_ff - l.avaluo) dif_avaluo
  from av30_proceso.proceso s
  join avaluo30.linea_sin_ff l
        on l.avaluo_sin_ff is not null
  join av30_catastro.predio P
        on p.id_catastro = s.id_catastro
       and p.rol = l.rol
  join av30_simulacion.predio_avaluo a
        on a.id_proceso = s.id
       and a.rol = l.rol
  left join av30_simulacion.predio_avaluo_exento e
        on e.id_proceso = s.id
       and e.rol = l.rol
 where s.id = 360
 group by 1, 2, 3, 4, 5, 6;

alter table avaluo30.predio_sin_ff add primary key(rol);

alter table avaluo30.predio_sin_ff
    add frente decimal(8,2),
    add factor_exencion decimal(10,6),
    add avaluo_exento_factor_sim0 decimal(20,0),
    add avaluo_exento_habitacional_sim0 decimal(20,0),
    add avaluo_exento_sim0 decimal(20,0) as (greatest(coalesce(avaluo_exento_factor_sim0, 0),
                                                      coalesce(avaluo_exento_habitacional_sim0, 0))),
    add factor_exencion_real decimal(10,6),
    add avaluo_sin_ff decimal(20,0) as (avaluo + dif_avaluo),
    add avaluo_exento_factor_sin_ff decimal(20,0),
    add avaluo_exento_habitacional_sin_ff decimal(20,0),
    add avaluo_exento_sin_ff decimal(20,0) as (greatest(coalesce(avaluo_exento_factor_sin_ff, 0),
                                                        coalesce(avaluo_exento_habitacional_sin_ff, 0))),
    add cuota_comparacion decimal(20,0),
    add cuota_sag decimal(20,0),
    add cuota_neta1 decimal(20,0),
    add cuota_sobretasa1 decimal(20,0),
    add cuota_adicional1 decimal(20,0),
    add cuota_total1 decimal(20,0),
    add cuota_sag_sim0 decimal(20,0),
    add cuota_neta1_sim0 decimal(20,0),
    add cuota_sobretasa1_sim0 decimal(20,0),
    add cuota_adicional1_sim0 decimal(20,0),
    add cuota_total1_sim0 decimal(20,0),
    add cuota_sag_sin_ff decimal(20,0),
    add cuota_neta1_sin_ff decimal(20,0),
    add cuota_sobretasa1_sin_ff decimal(20,0),
    add cuota_adicional1_sin_ff decimal(20,0),
    add cuota_total1_sin_ff decimal(20,0),
    add concepto1 varchar(1);

-- eliminamos predios futuros
delete from avaluo30.predio_sin_ff f
 where rol in (select p.rol
                 from av30_proceso.proceso s
                 join av30_proceso.eac eac 
                       on eac.eac = s.eac
                 join av30_catastro.predio p 
                       on p.id_catastro = s.id_catastro 
                      and p.ano_vigencia_desde >= eac.ano
                where s.id = 360);

-- eliminamos predios de comunas exentas
delete
  from avaluo30.predio_sin_ff
 where cod_comuna_actual in ('05101', '12301', '12302', '12304', '12401');

-- eliminamos predios con exencion 100% debido a codigo de exencion
delete 
  from avaluo30.predio_sin_ff p
 where p.avaluo = p.avaluo_exento 
   and exists(select 1
                from av30_stage.simpreeac s 
               where s.rol = p.rol
                 and greatest(s.porc_exe_1, s.porc_exe_2) = 100);

-- eliminamos los que tienen exencion habitacional 100%, y al eliminar coef ff se mantienen bajo el monto de exencion
delete
  from avaluo30.predio_sin_ff
 where avaluo_sin_ff <= 47360490
   and avaluo_exento = avaluo;

-- sim0:
-- avaluo_exento_habitacional_sim0:
update avaluo30.predio_sin_ff p
  join av30_proceso.proceso s
        on s.id = 360
  join av30_catastro.predio pc
        on pc.id_catastro = s.id_catastro 
       and pc.rol = p.rol
   set p.avaluo_exento_habitacional_sim0 = least(p.avaluo, 47360490)
                                         -- least para no excederse del monto del predio
 where p.tipo not in ('BC', 'PA', 'RP')  -- omitimos RP pq no tiene sentido en ana_predio_sin_ff
   and p.avaluo_exento = least(p.avaluo, 47360490);

-- factor_exencion:
update avaluo30.predio_sin_ff p
  join av30_stage.simpreeac s 
        on s.rol = p.rol
       and greatest(s.porc_exe_1, s.porc_exe_2) > 0
   set p.factor_exencion = greatest(s.porc_exe_1, s.porc_exe_2) / 100
 where p.avaluo_exento_sim0 != coalesce(p.avaluo_exento, 0);

-- avaluo_exento_factor_sim0 (deberia ser columna calculada)
update avaluo30.predio_sin_ff
   set avaluo_exento_factor_sim0 = factor_exencion * avaluo
 where factor_exencion > 0;

-- para confirmar que calculo es correcto
select p.rol,
       p.tipo,
       pc.cod_destino,
       p.avaluo,
       p.avaluo_exento,
       p.avaluo_exento_sim0,
       p.avaluo_exento - p.avaluo_exento_sim0 as dif,
       (p.avaluo_exento - p.avaluo_exento_sim0) / p.avaluo_exento * 100 as porc,
       p.avaluo_exento / p.avaluo,
       greatest(sp.porc_exe_1, sp.porc_exe_2) factor_exencion
  from avaluo30.predio_sin_ff p
  join av30_proceso.proceso s
        on s.id = 360
  join av30_catastro.predio pc
        on pc.id_catastro = s.id_catastro 
       and pc.rol = p.rol
  join av30_stage.simpreeac sp
        on sp.rol = p.rol
 where p.avaluo_exento_sim0 != coalesce(p.avaluo_exento, 0)
   and (p.avaluo_exento - p.avaluo_exento_sim0) / p.avaluo_exento * 100 > 0.01
 order by 8 desc
 limit 20;

-- sin coef frente fondo:
-- avaluo_exento_habitacional_sin_ff:
update avaluo30.predio_sin_ff p
  join av30_proceso.proceso s
        on s.id = 360
  join av30_catastro.predio pc
        on pc.id_catastro = s.id_catastro 
       and pc.rol = p.rol
   set p.avaluo_exento_habitacional_sin_ff = least(p.avaluo_sin_ff, 47360490)
                                         -- least para no excederse del monto del predio
 where p.tipo not in ('BC', 'PA', 'RP')  -- omitimos RP pq no tiene sentido en ana_predio_sin_ff
   and p.avaluo_exento = least(p.avaluo, 47360490);

-- avaluo_exento_factor_sin_ff (deberia ser columna calculada)
update avaluo30.predio_sin_ff
   set avaluo_exento_factor_sin_ff = factor_exencion * avaluo_sin_ff
 where factor_exencion > 0;

-- condición frente < 4:
-- total de líneas:                                               834.223
-- líneas asociadas a predios, luego de eliminar predios exentos: 249.118
-- agregando condición frente < 4:                                 23.403
select count(*)
  from avaluo30.linea_sin_ff ls
  join avaluo30.predio_sin_ff ps
        on ps.rol = ls.rol
  join av30_proceso.proceso s
        on s.id = 360
  join av30_catastro.linea l
        on l.id_catastro = s.id_catastro 
       and l.rol = ls.rol 
       and l.tipo_terreno = 1 
       and l.num_linea = ls.num_linea 
       and l.frente < 4;

-- giro:

-- set cuota_comparacion, cuota_sag, cuota actual
update avaluo30.predio_sin_ff p
  join av30_stage.brmaecontot b 
        on b.rol = p.rol 
   set p.cuota_comparacion = b.cuota_comparacion,
       p.cuota_sag = b.reav1_sin_alza_gradual,
       p.cuota_neta1 = b.reav1_neta,
       p.cuota_sobretasa1 = b.reav1_sobretasa,
       p.cuota_adicional1 = b.reav1_adicional,
       p.cuota_total1 = b.reav1_total,
       p.concepto1 = b.reav1_concepto;

-- param:
update av30_proceso.proceso
   set tasa_baja = 0.893,
       tasa      = 1.042,
       monto_exencion_ext  =  47360490,
       monto_tasa_baja_ext = 169144585
 where id = 360;
 
-- sim 0:

-- cuota sag:
update avaluo30.predio_sin_ff p
  join av30_proceso.proceso S
        on s.id = 360 
   set p.cuota_sag_sim0 = 
           case when p.cod_destino_predio = 'H' 
           then
               s.tasa_baja * greatest(0, least(p.avaluo, s.monto_tasa_baja) - coalesce(p.avaluo_exento, 0))
             + s.tasa      * greatest(0, p.avaluo - greatest(s.monto_tasa_baja, coalesce(p.avaluo_exento, 0)))
           else
               s.tasa      * (p.avaluo - coalesce(p.avaluo_exento, 0))
           end
           * 0.01 -- tasas son porcentajes
           * 0.5  -- cuota semestral
 where p.concepto1 != '4';

-- verificacion:
select abs(cuota_sag_sim0 - cuota_sag) dif, count(*)
  from avaluo30.predio_sin_ff
 where concepto1 != '4'
 group by 1
 order by 1 desc;

-- neta 1:
update avaluo30.predio_sin_ff p
  join av30_proceso.proceso s on s.id = 360 
   set p.cuota_neta1_sim0 = least(greatest(p.cuota_comparacion, s.cuota_base_minima) * 1.25, p.cuota_sag)
 where p.concepto1 != '4';

-- verificacion
select abs(cuota_neta1_sim0 - cuota_neta1) dif, count(*)
  from avaluo30.predio_sin_ff
 where concepto1 != '4'
 group by 1
 order by 1 desc;

-- adicional 1:
update avaluo30.predio_sin_ff p
  join av30_proceso.proceso s on s.id = 360 
   set p.cuota_adicional1_sim0 = 
          0.00025               -- factor contribucion adicional
        * 0.5                   -- obtiene cuota semestral
        * case when p.cod_destino_predio = 'H'
              then greatest(0, p.avaluo - greatest(coalesce(p.avaluo_exento, 0), coalesce(s.monto_tasa_baja, 0)))
              else p.avaluo - coalesce(p.avaluo_exento, 0)
          end  
 where p.concepto1 != '4'
   and p.cuota_adicional1 > 0;

-- verificacion:
select abs(coalesce(cuota_adicional1_sim0, 0) - coalesce(cuota_adicional1, 0)),
       count(*)
  from avaluo30.predio_sin_ff
 where concepto1 != '4'
   and cuota_adicional1 > 0
 group by 1
 order by 1 desc;

-- sobretasa 1:
update avaluo30.predio_sin_ff
   set cuota_sobretasa1_sim0 = cuota_sag
 where concepto1 != '4'
   and cuota_sobretasa1 > 0;

-- verificacion:
select abs(coalesce(cuota_sobretasa1_sim0, 0) - coalesce(cuota_sobretasa1, 0)),
       count(*)
  from avaluo30.predio_sin_ff
 where concepto1 != '4'
   and cuota_sobretasa1 > 0
 group by 1
 order by 1 desc;

-- total 1:
update avaluo30.predio_sin_ff
   set cuota_total1_sim0 = coalesce(cuota_neta1_sim0, 0) 
                         + coalesce(cuota_adicional1_sim0, 0) 
                         + coalesce(cuota_sobretasa1_sim0, 0)
 where concepto1 != '4';

-- verificacion:
select abs(coalesce(cuota_total1_sim0, 0) - coalesce(cuota_total1, 0)),
       count(*)
  from avaluo30.predio_sin_ff
 where concepto1 != '4'
 group by 1
 order by 1 desc;

-- giro sin ff:

-- cuota sag:
update avaluo30.predio_sin_ff p
  join av30_proceso.proceso S
        on s.id = 360 
   set p.cuota_sag_sin_ff = 
           case when p.cod_destino_predio = 'H' 
           then
               s.tasa_baja * greatest(0, least(p.avaluo_sin_ff, s.monto_tasa_baja) - coalesce(p.avaluo_exento_sin_ff, 0))
             + s.tasa      * greatest(0, p.avaluo_sin_ff - greatest(s.monto_tasa_baja, coalesce(p.avaluo_exento_sin_ff, 0)))
           else
               s.tasa      * (p.avaluo_sin_ff - coalesce(p.avaluo_exento_sin_ff, 0))
           end
           * 0.01 -- tasas son porcentajes
           * 0.5  -- cuota semestral
 where p.concepto1 != '4';

-- cuota neta:
update avaluo30.predio_sin_ff p
  join av30_proceso.proceso s on s.id = 360 
   set p.cuota_neta1_sin_ff = least(greatest(p.cuota_comparacion, s.cuota_base_minima) * 1.25, p.cuota_sag_sin_ff)
 where p.concepto1 != '4';

-- cuota adicional:
update avaluo30.predio_sin_ff p
  join av30_proceso.proceso s on s.id = 360 
   set p.cuota_adicional1_sin_ff = 
          0.00025               -- factor contribucion adicional
        * 0.5                   -- obtiene cuota semestral
        * case when p.cod_destino_predio = 'H'
              then greatest(0, p.avaluo_sin_ff - greatest(coalesce(p.avaluo_exento_sin_ff, 0), coalesce(s.monto_tasa_baja, 0)))
              else p.avaluo_sin_ff - coalesce(p.avaluo_exento_sin_ff, 0)
          end  
 where p.concepto1 != '4'
   and p.cuota_adicional1 > 0;

-- sobretasa
update avaluo30.predio_sin_ff
   set cuota_sobretasa1_sin_ff = cuota_sag_sin_ff
 where concepto1 != '4'
   and cuota_sobretasa1 > 0;

-- total 1:
update avaluo30.predio_sin_ff
   set cuota_total1_sin_ff = coalesce(cuota_neta1_sin_ff, 0) 
                           + coalesce(cuota_adicional1_sin_ff, 0) 
                           + coalesce(cuota_sobretasa1_sin_ff, 0)
 where concepto1 != '4';

-- agregamos frente al analisis
update avaluo30.predio_sin_ff p
  join av30_proceso.proceso s
        on s.id = 360
  join av30_catastro.linea l 
        on l.id_catastro = s.id_catastro 
       and l.rol = p.rol
       and l.tipo_terreno = 1
   set p.frente = l.frente;
