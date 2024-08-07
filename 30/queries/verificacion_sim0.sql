-- 24/07/2024

create table avaluo30.dif as
select l.rol,
       l.tipo as tipo_linea,
       l.num_linea,
       'coef depreciacion' diferencia
  from av30_proceso.proceso s
  join av30_catastro.linea l 
        on l.id_catastro = s.id_catastro 
       and l.tipo_construccion = 1
  join av30_simulacion.linea_construccion lc
        on lc.id_proceso = s.id_avaluo 
       and lc.rol = l.rol 
       and lc.num_linea = l.num_linea 
       and coalesce(lc.factor_depreciacion, 1) <> coalesce(l.factor_depreciacion, 1)
 where s.eac = '18' 
   and s.simulacion = 0;

alter table avaluo30.dif modify diferencia varchar(100);
alter table avaluo30.dif add omitir decimal(1);

insert into avaluo30.dif(
       rol,
       tipo_linea,
       num_linea,
       diferencia
)
select l.rol,
       l.tipo,
       l.num_linea,
       'coef excepcion'
  from av30_proceso.proceso s
  join av30_catastro.linea l 
        on l.id_catastro = s.id_catastro 
       and l.tipo_terreno = 1
  join av30_simulacion.linea_terreno lt
        on lt.id_proceso = s.id_avaluo 
       and lt.rol = l.rol 
       and lt.num_linea = l.num_linea 
       and coalesce(lt.factor_excepcion, 1) <> coalesce(l.factor_excepcion, 1)
 where s.eac = '18' 
   and s.simulacion = 0;

insert into avaluo30.dif(
       rol,
       tipo_linea,
       num_linea,
       diferencia
)
select l.rol,
       l.tipo,
       l.num_linea,
       'coef altura'
  from av30_proceso.proceso s
  join av30_catastro.linea l 
        on l.id_catastro = s.id_catastro 
       and l.tipo_terreno = 1
  join av30_simulacion.linea_terreno lt
        on lt.id_proceso = s.id_avaluo 
       and lt.rol = l.rol 
       and lt.num_linea = l.num_linea 
       and coalesce(lt.factor_altura, 1) <> coalesce(l.factor_altura, 1)
 where s.eac = '18' 
   and s.simulacion = 0;

insert into avaluo30.dif(
       rol,
       tipo_linea,
       num_linea,
       diferencia
)
select l.rol,
       l.tipo,
       l.num_linea,
       'coef frente fondo'
  from av30_proceso.proceso s
  join av30_catastro.linea l 
        on l.id_catastro = s.id_catastro 
       and l.tipo_terreno = 1
  join av30_simulacion.linea_terreno lt
        on lt.id_proceso = s.id_avaluo 
       and lt.rol = l.rol 
       and lt.num_linea = l.num_linea 
       and coalesce(lt.factor_frente_fondo, 1) <> coalesce(l.factor_frente_fondo, 1)
 where s.eac = '18' 
   and s.simulacion = 0;

insert into avaluo30.dif(
       rol,
       tipo_linea,
       num_linea,
       diferencia
)
select l.rol,
       l.tipo,
       l.num_linea,
       'coef superficie'
  from av30_proceso.proceso s
  join av30_catastro.linea l 
        on l.id_catastro = s.id_catastro 
       and l.tipo_terreno = 1
  join av30_simulacion.linea_terreno lt
        on lt.id_proceso = s.id_avaluo 
       and lt.rol = l.rol 
       and lt.num_linea = l.num_linea 
       and coalesce(lt.factor_superficie, 1) <> coalesce(l.factor_superficie, 1)
 where s.eac = '18' 
   and s.simulacion = 0;

insert into avaluo30.dif(
       rol,
       tipo_linea,
       num_linea,
       diferencia
)
select l.rol,
       l.tipo,
       l.num_linea,
       'coef corrector terreno'
  from av30_proceso.proceso s
  join av30_catastro.linea l 
        on l.id_catastro = s.id_catastro 
       and l.tipo_terreno = 1
  join av30_simulacion.linea_terreno lt
        on lt.id_proceso = s.id_avaluo 
       and lt.rol = l.rol 
       and lt.num_linea = l.num_linea 
       and coalesce(lt.factor_corrector_terreno, 1) <> coalesce(l.factor_corrector_terreno, 1)
 where s.eac = '18' 
   and s.simulacion = 0;

-- revision
select diferencia,
       tipo_linea,
       omitir,
       count(*)
  from avaluo30.dif d 
 group by 1, 2, 3
 order by 1, 2, 3;

-- diferencias en corrector terreno no causadas por frente fondo, superficie
select d.rol,
       d.num_linea,
       l.factor_altura,
       l.factor_excepcion,
       lt.factor_excepcion,
       l.factor_corrector_terreno,
       lt.factor_corrector_terreno 
  from avaluo30.dif d
  join av30_proceso.proceso s
        on s.eac = '18' 
       and s.simulacion = 0
  join av30_catastro.linea l 
        on l.id_catastro = s.id_catastro
       and l.rol = d.rol 
       and l.tipo_terreno = 1
       and l.num_linea = d.num_linea 
  join av30_simulacion.linea_terreno lt
        on lt.id_proceso = s.id_avaluo 
       and lt.rol = l.rol 
       and lt.num_linea = l.num_linea 
  left join avaluo30.dif dff
        on dff.rol = d.rol
       and dff.diferencia = 'coef frente fondo' 
  left join avaluo30.dif ds
        on ds.rol = d.rol
       and ds.diferencia = 'coef superficie' 
 where d.diferencia = 'coef corrector terreno'
   and dff.rol is null
   and ds.rol is null;

alter table avaluo30.dif 
    add column avaluo_catastro decimal(20,0),
    add column avaluo_simulacion decimal(20,0),
    add comentario varchar(100);

alter table avaluo30.dif add index idx_dif_rol(rol);

insert into avaluo30.dif(
       rol,
       tipo_linea,
       num_linea,
       avaluo_catastro,
       avaluo_simulacion,
       diferencia)
select l.rol,
       l.tipo,
       l.num_linea,
       l.avaluo,
       a.avaluo,
       'avaluo linea'
  from av30_proceso.proceso s
  join av30_catastro.linea l
        on l.id_catastro = s.id_catastro 
  join av30_simulacion.linea_avaluo a
        on a.id_proceso = s.id_avaluo 
       and a.rol = l.rol 
       and a.tipo = l.tipo 
       and a.num_linea = l.num_linea 
       and a.avaluo <> l.avaluo 
 where s.eac = '18' 
   and s.simulacion = 0;

update dif d
  join dif dd
        on dd.diferencia = 'coef depreciacion'
       and dd.rol = d.rol
       and dd.tipo_linea = 'CO'
       and dd.num_linea = d.num_linea
   set d.omitir = 1,
       d.comentario = 'dif coef depreciacion'
 where d.diferencia = 'avaluo linea'
   and d.tipo_linea = 'CO';

update dif d
  join dif dd
        on dd.diferencia = 'coef corrector terreno'
       and dd.rol = d.rol
       and dd.tipo_linea = 'TN'
       and dd.num_linea = d.num_linea
   set d.omitir = 1,
       d.comentario = 'dif coef corrector terreno'
 where d.diferencia = 'avaluo linea'
   and d.tipo_linea = 'TN';

select count(*)
  from av30_proceso.proceso s
  join av30_catastro.predio p
        on l.id_catastro = s.id_catastro 
  join av30_simulacion.predio_avaluo a
        on a.id_proceso = s.id_avaluo 
       and a.rol = l.rol 
       and a.avaluo <> l.avaluo 
 where s.eac = '18' 
   and s.simulacion = 0;

-- diferencia en avaluo predios
insert into avaluo30.dif(
       rol,
       tipo_linea,
       num_linea,
       avaluo_catastro,
       avaluo_simulacion,
       diferencia)
select p.rol,
       '',
       0,
       p.avaluo,
       a.avaluo,
       'avaluo predio'
  from av30_proceso.proceso s
  join av30_catastro.predio p
        on p.id_catastro = s.id_catastro 
  join av30_simulacion.predio_avaluo a
        on a.id_proceso = s.id_avaluo 
       and a.rol = p.rol 
       and a.avaluo <> p.avaluo 
 where s.eac = '18' 
   and s.simulacion = 0
 order by 1, 3;

-- dif minima
update avaluo30.dif 
   set comentario = 'dif minima'
 where abs(avaluo_simulacion - avaluo_catastro) < 10000;

-- falta avaluo BC
update avaluo30.dif d
  join av30_proceso.proceso s
        on s.eac = '18' 
       and s.simulacion = 0
  join av30_catastro.predio p
        on p.id_catastro = s.id_catastro 
       and p.rol = d.rol
  join av30_catastro.bien_comun bc
        on bc.id_catastro = s.id_catastro 
       and bc.rol_predio = p.rol
  join av30_simulacion.predio_avaluo a
        on a.id_proceso = s.id_avaluo 
       and a.rol = p.rol 
       and a.avaluo <> p.avaluo 
       and a.avaluo_bienes_comunes = a.avaluo - p.avaluo
   set d.comentario = 'falta avaluo BC'    
 where d.diferencia = 'avaluo predio'
   and d.comentario is null;

/*
-- comparacion con simulacion anterior, no tiene sentido!
create table avaluo30.dif as
select a.rol,
       'dif en avaluo_lineas_construccion' diferencia
  from av30_proceso.proceso s
  join av30_proceso.proceso s0
        on s0.eac = '18' and s0.simulacion = 0
  join av30_simulacion.predio_avaluo a
        on a.id_proceso = s.id_avaluo 
  join av30_simulacion.predio_avaluo a0
        on a0.id_proceso = s0.id_avaluo 
       and a0.rol = a.rol
       and a0.avaluo <> a.avaluo
       and coalesce(a0.avaluo_lineas_construccion, 0) <> coalesce(a.avaluo_lineas_construccion, 0)
 where s.eac = '17' and s.es_final = 1;

-- entendiendo los datos...
select a.rol,
       a.avaluo_calc,
       a0.avaluo_calc 
  from av30_proceso.proceso s
  join av30_proceso.proceso s0
        on s0.eac = '18' and s0.simulacion = 0
  join av30_simulacion.predio_avaluo a
        on a.id_proceso = s.id_avaluo 
  join av30_simulacion.predio_avaluo a0
        on a0.id_proceso = s0.id_avaluo 
       and a0.rol = a.rol
       and a0.avaluo <> a.avaluo
       and coalesce(a0.avaluo_lineas_construccion, 0) = coalesce(a.avaluo_lineas_construccion, 0)
       and coalesce(a0.avaluo_lineas_terreno, 0) = coalesce(a.avaluo_lineas_terreno, 0)
       and coalesce(a0.avaluo_bienes_comunes, 0) = coalesce(a.avaluo_bienes_comunes, 0)
       -- and coalesce(a0.avaluo_construccion, 0) <> coalesce(a.avaluo_construccion, 0)
 where s.eac = '17' and s.es_final = 1;

select l0.cod_clase,
       cc.descripcion clase,
       count(*)
  from avaluo30.dif d 
  join av30_proceso.proceso s
        on s.eac = '17' and s.es_final = 1
  join av30_proceso.proceso s0
        on s0.eac = '18' and s0.simulacion = 0
  join av30_catastro.linea l0
        on l0.id_catastro = s0.id_catastro 
       and l0.rol = d.rol
       and l0.tipo_construccion = 1
  left join av30_param_construccion.clase_construccion cc 
        on cc.cod_clase = l0.cod_clase
  left join av30_catastro.linea l
        on l.id_catastro = s.id_catastro 
       and l.rol = d.rol
       and l.tipo_construccion = 1
       and l.num_linea = l0.num_linea
 where l.rol is null
 group by 1, 2
 order by 1;

-- 25/07/2024

-- diferencias en avaluo
 select count(*)
  from av30_proceso.proceso s0
  join av30_catastro.predio p
        on p.id_catastro = s0.id_catastro 
  join av30_simulacion.predio_avaluo a0
        on a0.id_proceso = s0.id_avaluo 
       and a0.rol = p.rol
       and a0.avaluo <> p.avaluo
 where s0.eac = '18' 
   and s0.simulacion = 0;

-- comparacion factor depreciacion
select l.rol,
       l.num_linea,
       l.factor_depreciacion,
       c0.factor_depreciacion 
  from av30_proceso.proceso s0
  join av30_catastro.predio p
        on p.id_catastro = s0.id_catastro 
  join av30_catastro.linea l 
        on l.id_catastro = s0.id_catastro 
       and l.rol = p.rol 
       and l.tipo_construccion = 1
  join av30_simulacion.linea l0
        on l0.id_proceso = s0.id_avaluo 
       and l0.rol = p.rol 
       and l0.tipo_construccion = 1
       and l0.num_linea = l.num_linea 
  join av30_simulacion.linea_avaluo a0
        on a0.id_proceso = s0.id_avaluo 
       and a0.rol = p.rol 
       and a0.tipo_construccion = 1
       and a0.num_linea = l.num_linea 
       and a0.avaluo <> l.avaluo
  join av30_simulacion.linea_construccion c0
        on c0.id_proceso = s0.id_avaluo 
       and c0.rol = p.rol 
       and c0.num_linea = l.num_linea 
       and c0.factor_depreciacion <> l.factor_depreciacion 
 where s0.eac = '18' 
   and s0.simulacion = 0
 limit 100;
*/