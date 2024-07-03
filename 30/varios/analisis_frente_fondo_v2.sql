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

/*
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
*/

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
alter table avaluo30.predios_con_ff add avaluo_exento_comuna_sin_ff decimal(20,0);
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
   and coalesce(factor_superficie, 1) <= coalesce(factor_excepcion, 1);

update avaluo30.predios_con_ff
   set avaluo_linea_sin_ff = avaluo_linea 
                           * coalesce(factor_excepcion, 1)
                           / (factor_frente_fondo * coalesce(factor_superficie, 1))
 where situacion is null
   and coalesce(factor_excepcion, 1) < coalesce(factor_superficie, 1);

-- podria cargarse al crear tabla
update avaluo30.predios_con_ff f
  join av30_stage.simpreeac p
        on p.rol = f.rol 
   set f.avaluo_predio = p.de_mon_avl_tot,
       f.avaluo_exento = p.de_mon_avl_exe,
       f.cod_destino = p.de_cod_dst,
       f.otro = p.de_otro
 where f.situacion is null; 

-- 18 casos con avaluo diferente entre v1 y v2 por correccion 
-- en calculo factor terreno, factor_excepcion < factor_superficie

update avaluo30.predios_con_ff
   set avaluo_predio_sin_ff = avaluo_predio
                            + (avaluo_linea_sin_ff - avaluo_linea)
 where situacion is null;

update avaluo30.predios_con_ff f
  join av30_proceso.proceso s
        on s.id = 360
  join av30_catastro.predio p 
        on p.id_catastro = s.id_catastro 
       and p.rol = f.rol
       and p.cod_comuna in ('05101', '12301', '12302', '12304', '12401')
   set f.situacion = 'comuna exenta',
       f.avaluo_exento_comuna_sin_ff = f.avaluo_predio_sin_ff
 where f.situacion is null;

update avaluo30.predios_con_ff f
  join av30_stage.simpreeac p 
        on p.rol = f.rol
       and p.de_mon_avl_tot = p.de_mon_avl_exe 
       and greatest(p.porc_exe_1, p.porc_exe_2) = 100
   set f.situacion = 'exento por cod exencion',
       f.avaluo_exento_factor_sin_ff = f.avaluo_predio_sin_ff
 where f.situacion is null;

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

-- no hay diferencias en avaluo exento, pese a 18 casos con diferencias en avaluo
-- (avaluo exento = 0, o avaluo exento = exencion habitacional)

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
   set avaluo_exento_sin_ff = greatest(coalesce(avaluo_exento_comuna_sin_ff, 0), 
                                       coalesce(avaluo_exento_factor_sin_ff, 0),
                                       coalesce(avaluo_exento_habitacional_sin_ff, 0)
                                      );

-- los predios que originalmente no tienen exencion mayor a la habitacional,
-- tampoco la tienen en la simulacion 
update avaluo30.predios_con_ff f
  join av30_proceso.proceso s on s.id = 360
   set f.avaluo_exento_sin_ff = s.monto_exencion 
 where f.situacion is null
   and f.avaluo_exento_sin_ff > s.monto_exencion
   and f.avaluo_exento = s.monto_exencion;

-- los predios que originalmente no tienen exención, tampoco tienen ahora
update avaluo30.predios_con_ff f
   set f.avaluo_exento_sin_ff = 0
 where f.situacion is null
   and f.avaluo_exento_sin_ff > 0
   and coalesce(f.avaluo_exento, 0) = 0;

-- correccion de factores de exencion con termino 2022 (habria que corregir set inicial)
update avaluo30.predios_con_ff f1 
  join avaluo30.predio_sin_ff f0
        on f0.rol = f1.rol
       and f0.avaluo_sin_ff = f1.avaluo_predio_sin_ff
       and coalesce(f0.avaluo_exento_sin_ff, 0) != coalesce(f1.avaluo_exento_sin_ff, 0)
  join av30_stage.simpreeac p
        on p.rol = f1.rol
       and greatest(
              case when p.de_ano_ter_exen_1 >= 2022 then p.porc_exe_1 else 0 end, 
              case when p.de_ano_ter_exen_2 >= 2022 then p.porc_exe_2 else 0 end) > 0
   set f1.factor_exencion = 
           greatest(
              case when p.de_ano_ter_exen_1 >= 2022 then p.porc_exe_1 else 0 end, 
              case when p.de_ano_ter_exen_2 >= 2022 then p.porc_exe_2 else 0 end) / 100
 where f1.situacion is null
   and f1.factor_exencion is null;

-- set avaluo_exento_factor_sin_ff pendientes 
update avaluo30.predios_con_ff
   set avaluo_exento_factor_sin_ff = factor_exencion * avaluo_predio_sin_ff
 where situacion is null
   and factor_exencion > 0
   and avaluo_exento_factor_sin_ff is null;

-- set avaluo_exento_sin_ff pendientes
update avaluo30.predios_con_ff f1 
  join avaluo30.predio_sin_ff f0
        on f0.rol = f1.rol
       and f0.avaluo_sin_ff = f1.avaluo_predio_sin_ff
       and coalesce(f0.avaluo_exento_sin_ff, 0) != coalesce(f1.avaluo_exento_sin_ff, 0)
   set f1.avaluo_exento_sin_ff = greatest(coalesce(f1.avaluo_exento_factor_sin_ff, 0), 
                                          coalesce(f1.avaluo_exento_habitacional_sin_ff, 0))
 where f1.situacion is null;

-- 18 diferencias en calculo de avaluo con primer intento,
-- debido a factor_excepcion < factor_superficie, 
select f0.rol,
       f1.factor_excepcion,
       f1.factor_superficie,
       f0.avaluo,
       f0.avaluo_sin_ff,
       f1.avaluo_predio_sin_ff,
       f0.avaluo_exento,
       f0.avaluo_exento_sin_ff,
       f1.avaluo_exento_sin_ff 
  from avaluo30.predio_sin_ff f0
  join avaluo30.predios_con_ff f1 
        on f1.rol = f0.rol
       and f1.situacion is null
       and f1.avaluo_predio_sin_ff != f0.avaluo_sin_ff 
 where f1.avaluo_predio < f1.avaluo_predio_sin_ff
   and f1.avaluo_predio_sin_ff < f0.avaluo_sin_ff;

-- verificamos que todos los predios con FF tienen solo una linea de terreno con FF
select nlineas, count(*)
  from (
select p.rol, count(*) nlineas
  from avaluo30.predios_con_ff p
  join av30_stage.simlinpre l
        on l.rol = p.rol 
       and l.dec_tipo_lin = 'T'
       and l.dec_nro = p.num_linea
 group by 1) t 
 group by 1;

-- asignamos frente desde las lineas con frente fondo
update avaluo30.predios_con_ff p
  join av30_stage.simlinpre l
        on l.rol = p.rol 
       and l.dec_tipo_lin = 'T'
       and l.dec_nro = p.num_linea
   set p.frente = l.det_frn 
 where p.frente is null;

-- giro
alter table avaluo30.predios_con_ff
    add frente decimal(8,2),
    add cuota_comparacion decimal(20,0),
    add cuota_sag decimal(20,0),
    add concepto1 varchar(1),
    add cuota_neta1 decimal(20,0),
    add cuota_sobretasa1 decimal(20,0),
    add cuota_adicional1 decimal(20,0),
    add cuota_total1 decimal(20,0),
    add concepto2 varchar(1),
    add cuota_neta2 decimal(20,0),
    add cuota_sobretasa2 decimal(20,0),
    add cuota_adicional2 decimal(20,0),
    add cuota_total2 decimal(20,0),
    add cuota_sag_sin_ff decimal(20,0),
    add concepto1_sin_ff varchar(1),
    add cuota_neta1_sin_ff decimal(20,0),
    add cuota_sobretasa1_sin_ff decimal(20,0),
    add cuota_adicional1_sin_ff decimal(20,0),
    add cuota_total1_sin_ff decimal(20,0),
    add concepto2_sin_ff varchar(1),
    add cuota_neta2_sin_ff decimal(20,0),
    add cuota_sobretasa2_sin_ff decimal(20,0),
    add cuota_adicional2_sin_ff decimal(20,0),
    add cuota_total2_sin_ff decimal(20,0);

-- set cuota_comparacion, cuota_sag, cuota actual
update avaluo30.predios_con_ff p
  join av30_stage.brmaecontot b 
        on b.rol = p.rol 
   set p.cuota_comparacion = b.cuota_comparacion,
       p.cuota_sag = b.reav1_sin_alza_gradual,
       p.concepto1 = b.reav1_concepto,
       p.cuota_neta1 = b.reav1_neta,
       p.cuota_sobretasa1 = b.reav1_sobretasa,
       p.cuota_adicional1 = b.reav1_adicional,
       p.cuota_total1 = b.reav1_total,
       p.concepto2 = b.reav2_concepto,
       p.cuota_neta2 = b.reav2_neta,
       p.cuota_sobretasa2 = b.reav2_sobretasa,
       p.cuota_adicional2 = b.reav2_adicional,
       p.cuota_total2 = b.reav2_total
 where p.situacion is null;

-- cuota SAG
update avaluo30.predios_con_ff p
  join av30_proceso.proceso S
        on s.id = 360 
   set p.cuota_sag_sin_ff = 
           case when p.cod_destino = 'H'
           then
               s.tasa_baja * greatest(0, least(p.avaluo_predio_sin_ff, s.monto_tasa_baja) - coalesce(p.avaluo_exento_sin_ff, 0))
             + s.tasa      * greatest(0, p.avaluo_predio_sin_ff - greatest(s.monto_tasa_baja, coalesce(p.avaluo_exento_sin_ff, 0)))
           else
               s.tasa      * (p.avaluo_predio_sin_ff - coalesce(p.avaluo_exento_sin_ff, 0))
           end
           * 0.01 -- tasas son porcentajes
           * 0.5  -- cuota semestral
 where p.situacion is null
   and p.concepto1 != '4';

-- comparacion con v1
select count(*)
  from avaluo30.predio_sin_ff f0
  join avaluo30.predios_con_ff f1
        on f1.rol = f0.rol 
       and f1.situacion is null
       and coalesce(f1.cuota_sag_sin_ff, 0) != coalesce(f0.cuota_sag_sin_ff, 0);

-- los 18 predios con avaluo diferente entre v1 y v2 tienen diferencia en cuota sag

-- cuota neta 1:
update avaluo30.predios_con_ff p
  join av30_proceso.proceso s on s.id = 360 
   set p.cuota_neta1_sin_ff = least(greatest(p.cuota_comparacion, s.cuota_base_minima) * 1.25, p.cuota_sag_sin_ff)
 where p.situacion is null
   and p.concepto1 != '4';

-- comparacion con v1
select count(*)
  from avaluo30.predio_sin_ff f0
  join avaluo30.predios_con_ff f1
        on f1.rol = f0.rol 
       and f1.situacion is null
       and coalesce(f1.cuota_neta1_sin_ff, 0) != coalesce(f0.cuota_neta1_sin_ff, 0);

-- 7 de los 18 predios con diferencia en cuota sag, entre v1 y v2, mantienen la diferencia en cuota neta 1

-- cuota adicional 1:
update avaluo30.predios_con_ff p
  join av30_proceso.proceso s on s.id = 360 
   set p.cuota_adicional1_sin_ff = 
          0.00025               -- factor contribucion adicional
        * 0.5                   -- obtiene cuota semestral
        * case when p.cod_destino = 'H'
              then greatest(0, p.avaluo_predio_sin_ff - greatest(coalesce(p.avaluo_exento_sin_ff, 0), coalesce(s.monto_tasa_baja, 0)))
              else p.avaluo_predio_sin_ff - coalesce(p.avaluo_exento_sin_ff, 0)
          end  
 where p.situacion is null
   and p.concepto1 != '4'
   and p.cuota_adicional1 > 0;

-- comparacion con v1
select count(*)
  from avaluo30.predio_sin_ff f0
  join avaluo30.predios_con_ff f1
        on f1.rol = f0.rol 
       and f1.situacion is null
       and coalesce(f1.cuota_adicional1_sin_ff, 0) != coalesce(f0.cuota_adicional1_sin_ff, 0);

-- 13 de los 18 predios con diferencia en avaluo, entre v1 y v2, mantienen la diferencia en cuota adicional 1

-- sobretasa
update avaluo30.predios_con_ff
   set cuota_sobretasa1_sin_ff = cuota_sag_sin_ff
 where situacion is null
   and concepto1 != '4'
   and cuota_sobretasa1 > 0;

-- comparacion con v1
select count(*)
  from avaluo30.predio_sin_ff f0
  join avaluo30.predios_con_ff f1
        on f1.rol = f0.rol 
       and f1.situacion is null
       and coalesce(f1.cuota_sobretasa1_sin_ff, 0) != coalesce(f0.cuota_sobretasa1_sin_ff, 0);

-- 3 de los 18 predios con diferencia en avaluo, entre v1 y v2, mantienen la diferencia en sobretasa 1

-- total 1:
update avaluo30.predios_con_ff
   set cuota_total1_sin_ff = coalesce(cuota_neta1_sin_ff, 0) 
                           + coalesce(cuota_adicional1_sin_ff, 0) 
                           + coalesce(cuota_sobretasa1_sin_ff, 0)
 where situacion is null
   and concepto1 != '4';

-- comparacion con v1
select count(*)
  from avaluo30.predio_sin_ff f0
  join avaluo30.predios_con_ff f1
        on f1.rol = f0.rol 
       and f1.situacion is null
       and coalesce(f1.cuota_total1_sin_ff, 0) != coalesce(f0.cuota_total1_sin_ff, 0);

-- 13 de los 18 predios con diferencia en avaluo, entre v1 y v2, mantienen la diferencia en cuota total 1

-- se deja cuota 2 por ahora, el BAM cambia, asi que habria que
-- considerar concepto2, al parecer el resto seria similar

select 'rol',
       'num_linea',
       'situacion',
       'cod_comuna',
       'manzana',
       'predio',
       'comuna',
       'direccion_regional',
       'cod_destino',
       'otro',
       'destino',
       'frente',
       'superficie',
       'ano_vigencia_desde',
       'ano_vigencia_hasta',
       'factor_excepcion',
       'factor_frente_fondo',
       'factor_superficie',
       'avaluo_linea',
       'avaluo_linea_sin_ff',
       'avaluo',
       'avaluo_exento',
       'cuota_comparacion',
       'cuota_sag',
       'concepto1',
       'cuota_neta1',
       'cuota_adicional1',
       'cuota_sobretasa1',
       'cuota_total1',
       'avaluo_predio_sin_ff',
       'avaluo_exento_sin_ff',
       'cuota_sag_sin_ff',
       'cuota_neta1_sin_ff',
       'cuota_adicional1_sin_ff',
       'cuota_sobretasa1_sin_ff',
       'cuota_total1_sin_ff' 
 union all
select p0.rol,
       coalesce(p.num_linea, '') as num_linea,
       coalesce(p.situacion, '') as situacion,
       p0.cod_comuna,
       p0.manzana,
       p0.num_predio,
       c.nombre comuna,
       dr.nombre direccion_regional,
       p0.cod_destino,
       coalesce(p.otro, '') as otro,
       d.nombre destino,
       coalesce(p.frente, l1.frente, l2.frente, l3.frente, l4.frente, '') as frente,
       coalesce(p0.superficie, '') as superficie,
       coalesce(p0.ano_vigencia_desde, '') as ano_vigencia_desde,
       coalesce(p0.ano_vigencia_hasta, '') as ano_vigencia_hasta,
       coalesce(p.factor_excepcion, ''),
       coalesce(p.factor_frente_fondo, ''),
       coalesce(p.factor_superficie, ''),
       coalesce(p.avaluo_linea, ''),
       coalesce(p.avaluo_linea_sin_ff, ''),
       b.reav_avl_total as avaluo,
       b.reav_avl_exento as avaluo_exento,
       b.cuota_comparacion,
       b.reav1_sin_alza_gradual as cuota_sag,
       b.reav1_concepto as concepto1,
       b.reav1_neta as cuota_neta1,
       b.reav1_adicional as cuota_adicional1,
       b.reav1_sobretasa as cuota_sobretasa1,
       b.reav1_total as cuota_total1,
       coalesce(p.avaluo_predio_sin_ff, ''),
       coalesce(p.avaluo_exento_sin_ff, ''),
       coalesce(p.cuota_sag_sin_ff, ''),
       coalesce(p.cuota_neta1_sin_ff, ''),
       coalesce(p.cuota_adicional1_sin_ff, ''),
       coalesce(p.cuota_sobretasa1_sin_ff, ''),
       coalesce(p.cuota_total1_sin_ff, '')
  from av30_proceso.proceso s 
  join av30_stage.brmaecontot b 
  join av30_catastro.predio p0
        on p0.id_catastro = s.id_catastro
       and p0.rol = b.rol
       and p0.tipo in ('RI', 'RP')
  join av30_general.comuna c 
        on c.codigo = p0.cod_comuna
  join av30_general.direccion_regional dr 
        on dr.codigo = c.cod_direccion_regional  
  left join av30_general.destino d 
        on d.codigo = p0.cod_destino
  left join avaluo30.predios_con_ff p
        on p.rol = b.rol
  left join av30_catastro.linea l1
        on l1.id_catastro = s.id_catastro
       and l1.rol = b.rol
       and l1.tipo_terreno = 1
       and l1.num_linea = 1
  left join av30_catastro.linea l2
        on l2.id_catastro = s.id_catastro
       and l2.rol = b.rol
       and l2.tipo_terreno = 1
       and l2.num_linea = 2
  left join av30_catastro.linea l3
        on l3.id_catastro = s.id_catastro
       and l3.rol = b.rol
       and l3.tipo_terreno = 1
       and l3.num_linea = 100
  left join av30_catastro.linea l4
        on l4.id_catastro = s.id_catastro
       and l4.rol = b.rol
       and l4.tipo_terreno = 1
       and l4.num_linea = 570
 where s.id = 360
  into outfile 'E:/Reavaluo_SNE_2023/REAV_NOAGRICOLA_2022/sim98/reav2022_sim98_sin_ff.csv' 
fields terminated by '|' 
 lines terminated by '\n';

-- predios con impacto en giro (export para MJ)
select 'rol',
       'num_linea',
       'cod_comuna',
       'manzana',
       'predio',
       'comuna',
       'direccion_regional',
       'cod_destino',
       'destino',
       'frente',
       'superficie',
       'ano_vigencia_desde',
       'ano_vigencia_hasta',
       'coef_caso_excepcional',
       'coef_frente_fondo',
       'coef_superficie',
       'avaluo_linea',
       'avaluo_linea_sin_ff',
       'avaluo_predio',
       'avaluo_exento',
       'cuota_comparacion',
       'cuota_sag',
       'concepto1',
       'cuota_neta1',
       'cuota_adicional1',
       'cuota_sobretasa1',
       'cuota_total1',
       'avaluo_predio_sin_ff',
       'avaluo_exento_sin_ff',
       'cuota_sag_sin_ff',
       'cuota_neta1_sin_ff',
       'cuota_adicional1_sin_ff',
       'cuota_sobretasa1_sin_ff',
       'cuota_total1_sin_ff' 
 union all
select p0.rol,
       coalesce(p.num_linea, '') as num_linea,
       p0.cod_comuna,
       p0.manzana,
       p0.num_predio,
       c.nombre comuna,
       dr.nombre direccion_regional,
       p0.cod_destino,
       d.nombre destino,
       coalesce(p.frente, l1.frente, l2.frente, l3.frente, l4.frente, '') as frente,
       coalesce(p0.superficie, '') as superficie,
       coalesce(p0.ano_vigencia_desde, '') as ano_vigencia_desde,
       coalesce(p0.ano_vigencia_hasta, '') as ano_vigencia_hasta,
       coalesce(p.factor_excepcion, ''),
       coalesce(p.factor_frente_fondo, ''),
       coalesce(p.factor_superficie, ''),
       coalesce(p.avaluo_linea, ''),
       coalesce(p.avaluo_linea_sin_ff, ''),
       b.reav_avl_total as avaluo,
       b.reav_avl_exento as avaluo_exento,
       b.cuota_comparacion,
       b.reav1_sin_alza_gradual as cuota_sag,
       b.reav1_concepto as concepto1,
       b.reav1_neta as cuota_neta1,
       b.reav1_adicional as cuota_adicional1,
       b.reav1_sobretasa as cuota_sobretasa1,
       b.reav1_total as cuota_total1,
       coalesce(p.avaluo_predio_sin_ff, ''),
       coalesce(p.avaluo_exento_sin_ff, ''),
       coalesce(p.cuota_sag_sin_ff, ''),
       coalesce(p.cuota_neta1_sin_ff, ''),
       coalesce(p.cuota_adicional1_sin_ff, ''),
       coalesce(p.cuota_sobretasa1_sin_ff, ''),
       coalesce(p.cuota_total1_sin_ff, '')
  from av30_proceso.proceso s 
  join avaluo30.predios_con_ff p
        on p.situacion is null
  join av30_stage.brmaecontot b 
        on b.rol = p.rol
       and coalesce(p.cuota_total1, 0) <> p.cuota_total1_sin_ff 
  join av30_catastro.predio p0
        on p0.id_catastro = s.id_catastro
       and p0.rol = b.rol
       and p0.tipo in ('RI', 'RP')
  join av30_general.comuna c 
        on c.codigo = p0.cod_comuna
  join av30_general.direccion_regional dr 
        on dr.codigo = c.cod_direccion_regional  
  left join av30_general.destino d 
        on d.codigo = p0.cod_destino
  left join av30_catastro.linea l1
        on l1.id_catastro = s.id_catastro
       and l1.rol = b.rol
       and l1.tipo_terreno = 1
       and l1.num_linea = 1
  left join av30_catastro.linea l2
        on l2.id_catastro = s.id_catastro
       and l2.rol = b.rol
       and l2.tipo_terreno = 1
       and l2.num_linea = 2
  left join av30_catastro.linea l3
        on l3.id_catastro = s.id_catastro
       and l3.rol = b.rol
       and l3.tipo_terreno = 1
       and l3.num_linea = 100
  left join av30_catastro.linea l4
        on l4.id_catastro = s.id_catastro
       and l4.rol = b.rol
       and l4.tipo_terreno = 1
       and l4.num_linea = 570
 where s.id = 360
  into outfile 'E:/Reavaluo_SNE_2023/REAV_NOAGRICOLA_2022/sim98/reav2022_sim98_sin_ff_impacta_giro.csv' 
fields terminated by '|' 
 lines terminated by '\n';
