use avaluo20;

-- revision de consistencia catastros diferentes semestres
select *
  from contribucion c1
 where c1.id_proceso in (470, 482)
 order by c1.rol,
       c1.id_proceso;
       
select min(c2.avaluo_total / c1.avaluo_total) min_av_total,
       max(c2.avaluo_total / c1.avaluo_total) max_av_total,
       min(c2.avaluo_exento / c1.avaluo_exento) min_av_exento,
       max(c2.avaluo_exento / c1.avaluo_exento) max_av_exento,
       min(c2.cuota_sin_alza_gradual / c1.cuota_sin_alza_gradual) min_cuota_sin_alza_gradual,
       max(c2.cuota_sin_alza_gradual / c1.cuota_sin_alza_gradual) max_cuota_sin_alza_gradual,
       min(c2.cuota_sobretasa / c1.cuota_sobretasa) min_cuota_sobretasa,
       max(c2.cuota_sobretasa / c1.cuota_sobretasa) max_cuota_sobretasa,
       min(c2.cuota_adicional / c1.cuota_adicional) min_cuota_adicional,
       max(c2.cuota_adicional / c1.cuota_adicional) max_cuota_adicional,
       min(c2.cuota_neta_bam_mbase / c1.cuota_neta_bam_mbase) min_cuota_neta_bam_mbase,
       max(c2.cuota_neta_bam_mbase / c1.cuota_neta_bam_mbase) max_cuota_neta_bam_mbase,
       min(c2.cuota_neta1 / c1.cuota_neta1) min_cuota_neta1,
       max(c2.cuota_neta1 / c1.cuota_neta1) max_cuota_neta1,
       min(c2.cuota_neta2 / c1.cuota_neta2) min_cuota_neta2,
       max(c2.cuota_neta2 / c1.cuota_neta2) max_cuota_neta2,
       min(c2.cuota1 / c1.cuota1) min_cuota1,
       max(c2.cuota1 / c1.cuota1) max_cuota1,
       min(c2.cuota2 / c1.cuota2) min_cuota2,
       max(c2.cuota2 / c1.cuota2) max_cuota2,
       max(abs(c2.cuota1_concepto - c1.cuota1_concepto)) dif_concepto1,
       max(abs(c2.cuota2_concepto - c1.cuota2_concepto)) dif_concepto2
  from contribucion c1
  join contribucion c2
        on c2.id_proceso = 487
       and c2.rol = c1.rol
 where c1.id_proceso = 494
 order by c1.rol,
       c1.id_proceso;

select id_proceso,
       rol,
       avaluo_total_anterior,
       avaluo_exento_anterior,
       avaluo_total,
       avaluo_exento,
       cuota_comparacion,
       cuota_sin_alza_gradual,
       cuota_neta1,
       cuota_neta2,
       cuota_sobretasa,
       cuota_adicional
  from contribucion
 where id_proceso in (482, 489)
   and rol in (
select c1.rol
  from contribucion c1
  join contribucion c2
        on c2.id_proceso = 482
       and c2.rol = c1.rol
 where c1.id_proceso = 489
   and (c2.cuota_adicional / c1.cuota_adicional < 1.04 or
        c2.cuota_adicional / c1.cuota_adicional > 1.07))
 order by rol,
       id_proceso;


-- revision
select c.nombre_comuna,
       c1.rol,
       p1.tipo,
       p1.avaluo_total,
       c1.avaluo_total,
       -- sum(h1.avaluo_total),
       round(c1.avaluo_total / p1.avaluo_total, 3) dif1,
       round(c1.avaluo_total * 1.053) av_total_ipc,
       round(c1.avaluo_total * 1.053 / p1.avaluo_total, 3) dif2,
       c2.avaluo_total,
       round(c2.avaluo_total / p1.avaluo_total, 3) dif3
  from contribucion c1
  join predio p1
        on p1.id_proceso = c1.id_proceso
       and p1.rol = c1.rol
       and p1.tipo = 'RI'
       -- and p.avaluo_terreno <> p.avaluo_total
  /* join predio h1
        on h1.id_proceso = c1.id_proceso
       and h1.rol_padre = c1.rol
       and h1.tipo = 'PA' */
  join comuna c
        on c.cod_comuna = p1.cod_comuna
  join contribucion c2
        on c2.id_proceso = 482
       and c2.rol = c1.rol
  join predio p2
        on p2.id_proceso = c2.id_proceso
       and p2.rol = c1.rol
 where c1.id_proceso = 470
   and (abs(round(c1.avaluo_total * 1.053) - c2.avaluo_total) >= 2 or
        abs(round(c1.avaluo_exento * 1.053) - c2.avaluo_exento) >= 2)
 /* group by c1.rol,
       p1.tipo,
       p1.avaluo_total,
       c1.avaluo_total,
       round(c1.avaluo_total / p1.avaluo_total, 3),
       round(c1.avaluo_total * 1.053),
       round(c1.avaluo_total * 1.053 / p1.avaluo_total, 3),
       c2.avaluo_total,
       round(c2.avaluo_total / p1.avaluo_total, 3) */
 order by 1, 2;

create table _diferencias as
select c.nombre_comuna,
       c1.rol,
       p1.tipo,
       'av total' tipo_dif,
       'diferencia en coeficiente frente fondo' descripcion,
       'catastro nuevo ok' estado
  from contribucion c1
  join predio p1
        on p1.id_proceso = c1.id_proceso
       and p1.rol = c1.rol
       and p1.tipo = 'RI'
       -- and p.avaluo_terreno <> p.avaluo_total
  join comuna c
        on c.cod_comuna = p1.cod_comuna
  join contribucion c2
        on c2.id_proceso = 482
       and c2.rol = c1.rol
  join predio p2
        on p2.id_proceso = c2.id_proceso
       and p2.rol = c1.rol
 where c1.id_proceso = 470
   and abs(round(c1.avaluo_total * 1.053) - c2.avaluo_total) >= 2;

insert into _diferencias(
       nombre_comuna,
       rol,
       tipo,
       tipo_dif,
       descripcion)
select c.nombre_comuna,
       c1.rol,
       p1.tipo,
       'av total' tipo_dif,
       'diferencia en padre, por analizar'
       /* p1.avaluo_total,
       c1.avaluo_total,
       round(c1.avaluo_total / p1.avaluo_total, 3) dif1,
       round(c1.avaluo_total * 1.053) av_total_ipc,
       round(c1.avaluo_total * 1.053 / p1.avaluo_total, 3) dif2,
       c2.avaluo_total,
       round(c2.avaluo_total / p1.avaluo_total, 3) dif3 */
  from contribucion c1
  join predio p1
        on p1.id_proceso = c1.id_proceso
       and p1.rol = c1.rol
       and p1.tipo <> 'RI'
       -- and p.avaluo_terreno <> p.avaluo_total
  join comuna c
        on c.cod_comuna = p1.cod_comuna
  join contribucion c2
        on c2.id_proceso = 482
       and c2.rol = c1.rol
  join predio p2
        on p2.id_proceso = c2.id_proceso
       and p2.rol = c1.rol
 where c1.id_proceso = 470
   and abs(round(c1.avaluo_total * 1.053) - c2.avaluo_total) >= 2
 order by 1, 2;

insert into _diferencias(
       nombre_comuna,
       rol,
       tipo,
       tipo_dif,
       descripcion)
select c.nombre_comuna,
       c1.rol,
       p1.tipo,
       'av_exento',
       'diferencia por analizar, parece ok'
       /* p1.avaluo_total,
       c1.avaluo_total,
       round(c1.avaluo_total / p1.avaluo_total, 3) dif1,
       round(c1.avaluo_total * 1.053) av_total_ipc,
       round(c1.avaluo_total * 1.053 / p1.avaluo_total, 3) dif2,
       c2.avaluo_total,
       round(c2.avaluo_total / p1.avaluo_total, 3) dif3 */
  from contribucion c1
  join predio p1
        on p1.id_proceso = c1.id_proceso
       and p1.rol = c1.rol
       -- and p1.tipo <> 'RI'
       -- and p.avaluo_terreno <> p.avaluo_total
  join comuna c
        on c.cod_comuna = p1.cod_comuna
  join contribucion c2
        on c2.id_proceso = 482
       and c2.rol = c1.rol
  join predio p2
        on p2.id_proceso = c2.id_proceso
       and p2.rol = c1.rol
 where c1.id_proceso = 470
   and abs(round(c1.avaluo_exento * 1.053) - c2.avaluo_exento) >= 2;

select * from cambio_moneda;

select d.nombre_comuna,
       p.rol,
       p.avaluo_total,
       sum(l.avaluo) av_lineas,
       round(c1.avaluo_total / 1.071) c1_av_total,
       round(c2.avaluo_total / 1.127763) c2_av_total,
       p.cod_exencion1,
       p.ano_exencion1,
       p.avaluo_exento,
       round(c1.avaluo_exento / 1.071) c1_av_exento,
       round(c2.avaluo_exento / 1.127763) c2_av_exento
  from (select distinct nombre_comuna, rol, tipo from _diferencias) d
  join contribucion c1
        on c1.id_proceso = 470
       and c1.rol = d.rol
  join contribucion c2
        on c2.id_proceso = 482
       and c2.rol = d.rol
  join predio p
        on p.id_proceso = c1.id_proceso
       and p.rol = d.rol
  join linea l
        on l.id_proceso = c1.id_proceso
       and l.rol = c1.rol
       and l.tipo_terreno = 1
 where d.tipo = 'RI'
 group by d.nombre_comuna,
       p.rol,
       p.avaluo_total,
       round(c1.avaluo_total / 1.071),
       round(c2.avaluo_total / 1.127763),
       p.avaluo_exento,
       round(c1.avaluo_exento / 1.071),
       round(c2.avaluo_exento / 1.127763)
 order by 1, 2;

select d.nombre_comuna,
       p.rol,
       p.avaluo_total,
       sum(h.avaluo_total) av_hijos,
       round(c1.avaluo_total / 1.071) c1_av_total,
       round(c2.avaluo_total / 1.127763) c2_av_total,
       p.cod_exencion1,
       p.ano_exencion1,
       p.avaluo_exento,
       round(c1.avaluo_exento / 1.071) c1_av_exento,
       round(c2.avaluo_exento / 1.127763) c2_av_exento
  from (select distinct nombre_comuna, rol, tipo from _diferencias) d
  join contribucion c1
        on c1.id_proceso = 470
       and c1.rol = d.rol
  join contribucion c2
        on c2.id_proceso = 482
       and c2.rol = d.rol
  join predio p
        on p.id_proceso = c1.id_proceso
       and p.rol = d.rol
  join predio h
        on h.id_proceso = c1.id_proceso
       and h.rol_padre = d.rol
       and h.tipo = 'PA'
 where d.tipo = 'RP'
 group by d.nombre_comuna,
       p.rol,
       p.avaluo_total,
       round(c1.avaluo_total / 1.071),
       round(c2.avaluo_total / 1.127763),
       p.avaluo_exento,
       round(c1.avaluo_exento / 1.071),
       round(c2.avaluo_exento / 1.127763)
 order by 1, 2;
 
select d.nombre_comuna,
       p.rol,
       h.rol,
       h.avaluo_total,
       h.cod_exencion1,
       h.ano_exencion1,
       h.avaluo_exento
  from (select distinct nombre_comuna, rol, tipo from _diferencias) d
  join contribucion c1
        on c1.id_proceso = 470
       and c1.rol = d.rol
  join contribucion c2
        on c2.id_proceso = 482
       and c2.rol = d.rol
  join predio p
        on p.id_proceso = c1.id_proceso
       and p.rol = d.rol
  join predio h
        on h.id_proceso = c1.id_proceso
       and h.rol_padre = d.rol
       and h.tipo = 'PA'
 where d.tipo = 'RP'
 order by 1, 2, 3;

