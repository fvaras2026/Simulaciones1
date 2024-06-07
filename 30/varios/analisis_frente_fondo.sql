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

fase2, corrigiendo contribuciones:
1. crear tabla con rol, datos principales
2. creat tabla predios_con_ff, situacion, ingresar los descartes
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

-- revision lineas (av30_stage.simlinpre), para comparar con simlinpre.csv:
select count(*),            --           4.727.746
       sum(dec_avaluo),     -- 229.859.733.657.143
       sum(det_aj_ff)       --           4.615.224,9
  from av30_stage.simlinpre
 where dec_tipo_lin = 'T'; 

-- revision predios (av30_stage.simpreeac), para comparar con simpreeac.csv:
select count(*),            --           7.621.145
       sum(de_mon_avl_tot), -- 472.337.942.336.355
       sum(de_mon_avl_exe)  -- 222.176.871.083.990
  from av30_stage.simpreeac;

-- revision giro (av30_stage.brmaecontot), para comparar con brmaecontot.csv:
select count(*),                              --           7.580.045
       sum(reav_avl_total),                   -- 406.916.167.313.388
       sum(reav_avl_exento),                  -- 213.529.487.360.553
       sum(cuota_comparacion),                --     870.632.151.719
       sum(cuota_base),                       --     893.741.288.468
       sum(reav1_sin_alza_gradual),           --     966.962.594.580
       sum(cast(reav1_concepto as unsigned)), --           4.459.579
       sum(reav1_neta),                       --     883.368.217.566
       sum(reav1_adicional),                  --      17.357.438.226
       sum(reav1_sobretasa),                  --      47.261.662.050
       sum(reav1_total),                      --     947.987.317.842
       sum(cast(reav2_concepto as unsigned)), --           3.914.793
       sum(reav2_neta),                       --     913.874.087.568
       sum(reav2_adicional),                  --      17.365.114.468
       sum(reav2_sobretasa),                  --      47.261.662.050
       sum(reav2_total)                       --     978.500.864.086
  from av30_stage.brmaecontot;

-- revision lineas en modelo
select count(*),
       sum(a.avaluo),
       sum(t.factor_frente_fondo)
  from av30_proceso.proceso s
  join av30_catastro.linea l
        on l.id_catastro = s.id_catastro
       and l.tipo_terreno = 1
  join av30_simulacion.linea_terreno t
        on t.id_proceso = s.id
       and t.rol = l.rol
       and t.num_linea = l.num_linea
  join av30_simulacion.linea_avaluo a
        on a.id_proceso = s.id
       and a.rol = l.rol
       and a.tipo = l.tipo
       and a.num_linea = l.num_linea
 where s.id = 360;

-- revision predios en modelo
select count(*),
       sum(a.avaluo),
       sum(e.avaluo_exento)
  from av30_proceso.proceso s
  join av30_catastro.predio p
        on p.id_catastro = s.id_catastro 
  join av30_simulacion.predio_avaluo a
        on a.id_proceso = s.id 
       and a.rol = p.rol
  left join av30_simulacion.predio_avaluo_exento e
        on e.id_proceso = s.id 
       and e.rol = p.rol
 where s.id = 360;

-- revision giro (av30_stage.brmaecontot, casos no BAM):
select count(*),                              --           7.448.626
       sum(reav_avl_total),                   -- 396.380.920.546.296
       sum(reav_avl_exento),                  -- 207.284.032.229.009
       sum(cuota_comparacion),                --     854.641.354.483
       sum(cuota_base),                       --     877.662.444.084
       sum(reav1_sin_alza_gradual),           --     947.762.047.630
       sum(cast(reav1_concepto as unsigned)), --           3.933.903
       sum(reav1_neta),                       --     880.857.523.072
       sum(reav1_adicional),                  --      17.357.295.652
       sum(reav1_sobretasa),                  --      47.261.662.050
       sum(reav1_total),                      --     945.476.480.774
       sum(cast(reav2_concepto as unsigned)), --           3.739.074
       sum(reav2_neta),                       --     896.855.940.394
       sum(reav2_adicional),                  --      17.357.295.652
       sum(reav2_sobretasa),                  --      47.261.662.050
       sum(reav2_total)                       --     961.474.898.096
  from av30_stage.brmaecontot
 where reav1_concepto != '4';

-- AQUI VAMOS
-- revision giro en modelo, casos no BAM:
select count(*),                              --           7.448.626
       sum(cb.avaluo),                        -- 396.380.920.546.296
       sum(cb.avaluo_exento),                 -- 207.284.032.229.009
       sum(cb.cuota_comparacion),             --     854.641.354.483
       sum(cb.cuota_base),                    --     877.662.444.084
       sum(cast(cs1.concepto as unsigned)),   --           3.933.903
       sum(cs1.neta),                         --     880.857.523.072
       sum(cs1.adicional),                    --      17.357.295.652
       sum(cs1.sobretasa),                    --      47.261.662.050
       sum(cs1.total),
       sum(cast(cs2.concepto as unsigned)),   --
       sum(cs2.neta),                         --
       sum(cs2.adicional),                    --
       sum(cs2.sobretasa),                    --
       sum(cs2.total)
  from av30_proceso.proceso s
  join av30_simulacion.cuota_base cb 
        on cb.id_proceso = s.id
  join av30_simulacion.cuota_semestral cs1 
        on cs1.id_proceso = s.id 
       and cs1.rol = cb.rol 
       and cs1.cuota = 1
       and cs1.concepto != '4'
  join av30_simulacion.cuota_semestral cs2
        on cs2.id_proceso = s.id 
       and cs2.rol = cb.rol 
       and cs2.cuota = 2
       and cs2.concepto != '4'
 where s.id = 360;

-- definicion en create table av30_simulacion.cuota_semestral (se muestra a modo de contexto):
    neta decimal(20,0) as (
        case when bam_aplica = 1 then coalesce(neta_bam, 0) else neta_calc end),
    adicional decimal(20,0) as (
        case when bam_aplica = 1 then coalesce(adicional_bam, 0) else adicional_calc end),
    sobretasa decimal(20,0) as (
        case when bam_aplica = 1 then coalesce(sobretasa_bam, 0) else sobretasa_calc end),

-- insert realizado desde brmaexontot (se muestra a modo de contexto):
insert into av30_simulacion.cuota_semestral (
       id_proceso,
       rol,
       es_futuro,
       ano_eac,
       cuota,
       sin_alza_gradual,
       neta_calc,
       adicional_calc,
       sobretasa_calc,
       neta_bam
)
select s.id,
       c.rol,
       case when p.ano_vigencia_desde < eac.ano then 0 else 1 end,
       eac.ano,
       1,
       c.reav1_sin_alza_gradual,
       -- se modifico el dato para casos BAM, buscando consistencia con nuestro modelo
       case when c.reav1_concepto = '4' then c.reav2_neta else c.reav1_neta end,
       c.reav1_adicional,
       c.reav1_sobretasa,
       case when c.reav1_concepto = '4' then c.contribucion_con_bam else null end
  from av30_stage.brmaecontot c
  join av30_proceso.proceso s -- simulacion reavaluo
        on s.id = 360
  join av30_proceso.eac eac
        on eac.eac = s.eac
  join av30_catastro.predio P
        on p.id_catastro = s.id_catastro
       and p.rol = c.rol;

-- SAS (en desarrollo):
select 'rol',
       'cod_comuna',
       'comuna',
       'direccion_regional',
       'cod_destino',
       'destino',
       'ano_vigencia_desde',
       'ano_vigencia_hasta',
       'avaluo_total',
       'avaluo_total_sin_ff' 
 union all
select p.rol,
       p.cod_comuna,
       c.nombre comuna,
       dr.nombre direccion_regional,
       p.cod_destino,
       d.nombre destino,
       f.frente,
       -- coef frente fondo
       coalesce(p.ano_vigencia_desde, ''),
       coalesce(p.ano_vigencia_hasta, ''),
       f.avaluo,
       f.avaluo_exento,
       f.cuota_comparacion,
       f.cuota_sag,
       f.cuota_neta1,
       f.cuota_adicional1,
       f.cuota_sobretasa1,
       f.cuota_total1,
       f.avaluo_sin_ff,
       f.avaluo_exento_sin_ff,
       f.cuota_sag_sin_ff,
       f.cuota_neta1_sin_ff,
       f.cuota_adicional1_sin_ff,
       f.cuota_sobretasa1_sin_ff,
       f.cuota_total1_sin_ff 
  from av30_proceso.proceso s 
  join av30_catastro.predio p
        on p.id_catastro = s.id_catastro
       and p.tipo in ('RI', 'RP')
  join av30_general.comuna c 
        on c.codigo = p.cod_comuna
  join av30_general.direccion_regional dr 
        on dr.codigo = c.cod_direccion_regional  
  left join av30_general.destino d 
        on d.codigo = p.cod_destino
  left join avaluo30.predio_sin_ff f
        on f.rol = p.rol
       -- agregado el 09/05, para omitir los predios padres, que no tienen lineas, por lo que no deben estar en predio_sin_ff
       -- (ademas hay un BC en ana_predio_sin_ff, pero solo tiene una copropiedad, con prorrateo 0, asi que no impacta)
       and f.tipo in ('RI')
 where s.id = 360
 limit 20;

 -- 30/05/2024:
create table avaluo30.cuota as
select c.rol,
       p.ano_vigencia_desde,
       case when p.ano_vigencia_desde < eac.ano then 0 else 1 end as es_futuro,
       c.reav1_concepto as concepto1,
       c.reav1_sin_alza_gradual as cuota_sag1,
       c.reav1_neta as neta1,
       c.reav1_adicional as adicional1,
       c.reav1_sobretasa as sobretasa1,
       c.contribucion_con_bam as cuota_bam,
       c.reav1_total as total1,
       c.reav2_concepto as concepto2,
       c.reav2_sin_alza_gradual as cuota_sag2,
       c.reav2_neta as neta2,
       c.reav2_adicional as adicional2,
       c.reav2_sobretasa as sobretasa2,
       c.reav2_total as total2
  from av30_stage.brmaecontot c
  join av30_proceso.proceso s -- simulacion reavaluo
        on s.id = 360
  join av30_proceso.eac eac
        on eac.eac = s.eac
  join av30_catastro.predio P
        on p.id_catastro = s.id_catastro
       and p.rol = c.rol;

alter table avaluo30.cuota add primary key(rol);

create table predios_con_ff as
select lt.rol,
       lt.num_linea,
       lt.factor_frente_fondo,
       lt.factor_excepcion,
       lt.factor_superficie 
  from av30_proceso.proceso s 
  join av30_simulacion.linea_terreno lt
        on lt.id_proceso = s.id
       and lt.factor_frente_fondo != 1
 where s.id = 360;

alter table avaluo30.predios_con_ff add primary key(rol);
alter table avaluo30.predios_con_ff add tipo_predio varchar(2);
alter table avaluo30.predios_con_ff add cod_destino varchar(1);
alter table avaluo30.predios_con_ff add otro varchar(5);
alter table avaluo30.predios_con_ff add frente decimal(8,2),
alter table avaluo30.predios_con_ff add factor_exencion decimal(10,6);
alter table avaluo30.predios_con_ff add avaluo_linea decimal(20,0);
alter table avaluo30.predios_con_ff add avaluo_linea_sin_ff decimal(20,0);
alter table avaluo30.predios_con_ff add avaluo_predio decimal(20,0);
alter table avaluo30.predios_con_ff add avaluo_predio_sin_ff decimal(20,0);
alter table avaluo30.predios_con_ff add avaluo_exento decimal(20,0);
alter table avaluo30.predios_con_ff add avaluo_exento_habitacional_sin_ff decimal(20,0);
alter table avaluo30.predios_con_ff add avaluo_exento_factor_sin_ff decimal(20,0);
alter table avaluo30.predios_con_ff add avaluo_exento_sin_ff decimal(20,0);
alter table avaluo30.predios_con_ff add situacion varchar(100);

update avaluo30.predios_con_ff f
  join av30_proceso.proceso s  
        on s.id = 360
  join av30_catastro.predio p 
        on p.id_catastro = s.id_catastro 
       and p.rol = f.rol
   set f.tipo_predio = p.tipo;

update avaluo30.predios_con_ff 
   set situacion = 'factor_excepcion > 1'
 where situacion is null
   and factor_excepcion > 1;

update avaluo30.predios_con_ff 
   set situacion = 'factor_frente_fondo >= factor_excepcion / factor_superficie'
 where situacion is null
   and factor_frente_fondo >= factor_excepcion / factor_superficie;

update avaluo30.predios_con_ff f
  join av30_proceso.proceso s
        on s.id = 360
  join av30_proceso.eac eac 
        on eac.eac = s.eac
  join av30_catastro.predio p 
        on p.id_catastro = s.id_catastro 
       and p.rol = f.rol
       and p.ano_vigencia_desde >= eac.ano
   set situacion = 'futuro'
 where f.situacion  is null;

update avaluo30.predios_con_ff f
  join av30_proceso.proceso s
        on s.id = 360
  join av30_catastro.predio p 
        on p.id_catastro = s.id_catastro 
       and p.rol = f.rol
       and p.cod_comuna in ('05101', '12301', '12302', '12304', '12401')
   set f.situacion = 'comuna exenta'
 where f.situacion is null;

update avaluo30.predios_con_ff f
  join av30_stage.simpreeac p 
        on p.rol = f.rol
       and p.de_mon_avl_tot = p.de_mon_avl_exe 
       and greatest(p.porc_exe_1, p.porc_exe_2) = 100
   set f.situacion = 'exento por cod exencion'
 where f.situacion is null;

-- podria cargarse al crear tabla
update avaluo30.predios_con_ff f
  join av30_stage.simlinpre l
        on l.rol = f.rol 
       and l.dec_tipo_lin = 'T'
       and l.dec_nro = f.num_linea
   set f.avaluo_linea = l.dec_avaluo 
 where f.situacion is null; 

-- factor terreno (para casos considerados, con factor_excepcion <= 1)
-- factor_terreno = least(factor_excepcion, factor_frente_fondo * factor_superficie) * factor_altura

update avaluo30.predios_con_ff
   set avaluo_linea_sin_ff = avaluo_linea / factor_frente_fondo
 where situacion is null
   and factor_superficie <= factor_excepcion;

update avaluo30.predios_con_ff
   set avaluo_linea_sin_ff = avaluo_linea 
                           * factor_excepcion
                           / (factor_frente_fondo * factor_superficie)
 where situacion is null
   and factor_excepcion < factor_superficie;

-- podria cargarse al crear tabla
update avaluo30.predios_con_ff f
  join av30_stage.simpreeac p
        on p.rol = f.rol 
   set f.avaluo_predio = p.de_mon_avl_tot,
       f.avaluo_exento = p.de_mon_avl_exe,
       f.cod_destino = p.de_cod_dst,
       f.otro = p.de_otro
 where f.situacion is null; 

update avaluo30.predios_con_ff
   set avaluo_predio_sin_ff = avaluo_predio
                            + (avaluo_linea_sin_ff - avaluo_linea)
 where situacion is null;

-- predios con exencion habitacional
update avaluo30.predios_con_ff f
  join av30_proceso.proceso s
        on s.id = 360
   set f.situacion = 'avaluo < exencion habitacional'
 where f.situacion is null
   and (f.cod_destino = 'H' or f.otro like '%H%') 
   and f.avaluo_predio_sin_ff <= s.monto_exencion;

update avaluo30.predios_con_ff f1
  left join avaluo30.predio_sin_ff f0
        on f0.rol = f1.rol 
   set f1.situacion = 'exento, avaluo bajo'
 where f1.situacion is null
   and f0.rol is null
   and f1.avaluo_predio = f1.avaluo_exento 
   and f1.avaluo_predio_sin_ff < 300000;

-- avaluo exento

-- si no tenia avaluo exento antes, tampoco lo tiene ahora
update avaluo30.predios_con_ff
   set avaluo_exento_sin_ff = 0
 where situacion is null  
   and avaluo_exento = 0;

-- avaluo exento habitacional
update avaluo30.predios_con_ff p
  join av30_proceso.proceso s
        on s.id = 360
   set p.avaluo_exento_habitacional_sin_ff = least(p.avaluo_predio_sin_ff, s.monto_exencion)
 where p.situacion is null
   and (p.cod_destino = 'H' or p.otro like '%H%');

-- factor_exencion:
update avaluo30.predios_con_ff p
  join av30_stage.simpreeac s 
        on s.rol = p.rol
       and greatest(
              case when s.de_ano_ter_exen_1 > 2022 then s.porc_exe_1 else 0 end, 
              case when s.de_ano_ter_exen_2 > 2022 then s.porc_exe_2 else 0 end) > 0
   set p.factor_exencion = 
           greatest(
              case when s.de_ano_ter_exen_1 > 2022 then s.porc_exe_1 else 0 end, 
              case when s.de_ano_ter_exen_2 > 2022 then s.porc_exe_2 else 0 end) / 100
 where p.situacion is null;

-- avaluo_exento_factor_sin_ff (deberia ser columna calculada)
update avaluo30.predios_con_ff
   set avaluo_exento_factor_sin_ff = factor_exencion * avaluo_predio_sin_ff
 where situacion is null
   and factor_exencion > 0;

update avaluo30.predios_con_ff 
   set avaluo_exento_sin_ff = greatest(coalesce(avaluo_exento_factor_sin_ff, 0), 
                                       coalesce(avaluo_exento_habitacional_sin_ff, 0));
