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
    add factor_exencion decimal(10,6),
    add avaluo decimal(20,0),
    add avaluo_exento decimal(20,0),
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
    add cuota_sag decimal(20,0);
