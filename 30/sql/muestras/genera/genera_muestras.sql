/*
create table av30_muestras.area_homogenea as
select ah.id_proceso, 
       ah.cod_comuna,
       ah.cod_ah,
       ah.valor_uf,
       count(*) as num_sne
  from av30_param_terreno.area_homogenea ah
  join av30_param_terreno.datos_linea d
        on d.id_proceso = ah.id_proceso
       and d.cod_comuna = ah.cod_comuna
       and d.cod_ah = ah.cod_ah
  join av30_param_predio.sne sne
        on sne.id_proceso = ah.id_proceso 
       and sne.rol = d.rol 
 where ah.id_proceso = 74
 group by 1, 2, 3;

alter table av30_muestras.area_homogenea
  add primary key(id_proceso, cod_comuna, cod_ah);
*/

create table av30_muestras.predio_ah as
select p.rol,
       p.tipo,
       p.rol_padre,
       p.cod_comuna,
       dtp.cod_ah
  from av30_proceso.proceso s
  join av30_catastro.predio p
        on p.id_catastro = s.id_catastro 
       and p.tipo in ('RI', 'RP')
  join av30_param_terreno.datos_terreno_predio dtp
        on dtp.id_param = s.id_param_datos_terreno_predio
       and dtp.rol = p.rol
 where s.es_final = 1
   and s.eac = '17';

alter table av30_muestras.predio_ah
  add primary key(rol);

create table av30_muestras.linea_ah as
select p.rol,
       p.tipo,
       p.rol_padre,
       dtl.num_linea,
       p.cod_comuna,
       dtl.cod_ah
  from av30_proceso.proceso s
  join av30_catastro.predio p
        on p.id_catastro = s.id_catastro 
       and p.tipo in ('RI', 'RP')
  join av30_param_terreno.datos_terreno_linea dtl 
        on dtl.id_param = s.id_param_datos_terreno_linea
       and dtl.rol = p.rol
 where s.es_final = 1
   and s.eac = '17';

alter table av30_muestras.linea_ah
  add primary key(rol, num_linea);

create table av30_muestras.area_homogenea_sne as
select cod_comuna,
       cod_ah,
       count(*) num_sne
  from (
select distinct 
       rol,
       cod_comuna,
       cod_ah
  from (
select rol,
       cod_comuna,
       cod_ah
  from av30_muestras.predio_ah
 union
select rol,
       cod_comuna,
       cod_ah
  from av30_muestras.linea_ah) t) t
 group by 1, 2;

alter table av30_muestras.area_homogenea_sne 
  add primary key(cod_comuna, cod_ah);

/*
create table av30_muestras.ah_muestra as
select distinct
       ah.cod_comuna,
       ah.cod_ah,
       ah.num_sne,
       ah.valor_uf as valor_actual,
       m.manzana,
       m.predio,
       m.id as id_muestra,
       m.tipo as tipo_muestra,
       case when sne.rol is not null then 1 else 0 end as sne,
       m.fecha as fecha_muestra,
       m.valor_unitario as valor_muestra
  from av30_muestras.area_homogenea ah
  join av30_param_terreno.datos_linea dl 
        on dl.id_proceso = ah.id_proceso
       and dl.cod_comuna = ah.cod_comuna
       and dl.cod_ah = ah.cod_ah
  join av30_muestras.muestra m 
        on m.rol = dl.rol
  left join av30_param_predio.sne sne
        on sne.id_proceso = ah.id_proceso
       and sne.rol = dl.rol 
 where ah.id_proceso = 74;
*/

/*
create table av30_muestras.ah_muestra as
select distinct
       ah.cod_comuna,
       ah.cod_ah,
       ah.num_sne,
       ah.valor_uf as valor_actual,
       d.cod_destino,
       m.manzana,
       m.predio,
       m.id as id_muestra,
       m.tipo as tipo_muestra,
       case when sne.rol is not null then 1 else 0 end as sne,
       m.fecha as fecha_muestra,
       m.valor_unitario as valor_muestra
  from av30_muestras.area_homogenea ah
  join av30_muestras.muestra m 
        on m.cod_comuna = ah.cod_comuna 
       and m.cod_ah = ah.cod_ah 
  left join av30_muestras.destinos_predios d
        on d.rol_actual = m.rol
  left join av30_param_predio.sne sne
        on sne.id_proceso = ah.id_proceso
       and sne.rol = m.rol 
 where ah.id_proceso = 74;

alter table av30_muestras.ah_muestra
  add index idx_ahm_aho(cod_comuna, cod_ah);

create table av30_muestras.muestra_sas as
select dr.codigo as cod_dr,
       dr.nombre as dr,
       c.codigo as cod_comuna,
       c.nombre comuna,
       ah.cod_ah,
       ah.num_sne,
       ah.valor_uf as valor_actual,
       m.manzana,
       m.predio,
       m.cod_destino,
       m.id_muestra,
       m.tipo_muestra,
       m.sne,
       m.fecha_muestra,
       m.valor_muestra
  from av30_muestras.area_homogenea ah
  join av30_general.comuna c 
        on c.codigo = ah.cod_comuna 
  join av30_general.direccion_regional dr 
        on dr.codigo = c.cod_direccion_regional 
  left join av30_muestras.ah_muestra m 
        on m.cod_comuna = ah.cod_comuna 
       and m.cod_ah = ah.cod_ah
 where ah.id_proceso = 74;
*/

create table av30_muestras.muestra_sas as
select dr.codigo as cod_dr,
       dr.nombre as dr,
       c.codigo as cod_comuna,
       c.nombre as comuna,
       vt.cod_ah,
       coalesce(ahs.num_sne, 0) as num_sne,
       vt.valor as valor_actual,
       m.rol,
       m.manzana,
       m.predio,
       d.cod_destino,
       m.id as id_muestra,
       m.tipo as tipo_muestra,
       0 as sne,
       m.fecha as fecha_muestra,
       m.valor_unitario as valor_muestra
  from av30_muestras.valor_terreno vt 
  join av30_general.comuna c 
        on c.codigo = vt.cod_comuna 
  join av30_general.direccion_regional dr 
        on dr.codigo = c.cod_direccion_regional 
  left join av30_muestras.area_homogenea_sne ahs
        on ahs.cod_comuna = vt.cod_comuna 
       and ahs.cod_ah = vt.cod_ah 
  left join av30_muestras.muestra m 
        on m.cod_comuna = vt.cod_comuna 
       and m.cod_ah = vt.cod_ah 
  left join av30_muestras.destinos_predios d
        on d.rol_actual = m.rol;

alter table av30_muestras.muestra_sas
  add index idx_ms_rol(rol);

update av30_muestras.muestra_sas m
  join av30_proceso.proceso s
        on s.es_final = 1
       and s.eac = '17'
  join av30_param_predio.sne sne 
        on sne.id_param = s.id_param_sne 
       and sne.rol = m.rol
   set m.sne = 1;

select count(*) from av30_muestras.area_homogenea;  --      8.774
select count(*) from av30_muestras.ah_muestra;      --    698.113
select count(*) from av30_muestras.muestra;         --    893.717
select count(*) from av30_muestras.muestra_sas;     --    699.645
select count(*) from av30_muestras.muestra_stg;     -- 14.895.511
