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

select count(*) from av30_muestras.area_homogenea;  --      8.774
select count(*) from av30_muestras.ah_muestra;      --    698.113
select count(*) from av30_muestras.muestra;         --    893.717
select count(*) from av30_muestras.muestra_sas;     --    699.645
select count(*) from av30_muestras.muestra_stg;     -- 14.895.511
