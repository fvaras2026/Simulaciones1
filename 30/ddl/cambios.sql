-- 2023/05/09:

-- sim 4:
-- paso temporal a param 235 (moneda construccion 2021/2)
delete 
  from av30_param_construccion.calidad 
 where id_proceso = -1;
insert into av30_param_construccion.calidad(
       id_proceso,
       cod_clase,
       calidad,
       valor_uf,
       valor_pesos,
       descripcion)
select -1,
       cod_clase,
       calidad,
       valor_uf,
       valor_pesos,
       descripcion
  from av30_param_construccion.calidad
 where id_proceso = 235;
-- construccion param 235
update av30_proceso.proceso 
   set factor_terreno = 0.5, 
       factor_construccion = 0.5, 
       moneda_construccion = 20212 
 where id = -1;

-- sim 5:
update av30_proceso.proceso 
   set factor_construccion = 1
 where id = -1;

-- sim 7:
-- vuelta a param 261 (moneda construccion 2020/1)
delete 
  from av30_param_construccion.calidad 
 where id_proceso = -1;
insert into av30_param_construccion.calidad(
       id_proceso,
       cod_clase,
       calidad,
       valor_uf,
       valor_pesos,
       descripcion)
select -1,
       cod_clase,
       calidad,
       valor_uf,
       valor_pesos,
       descripcion
  from av30_param_construccion.calidad
 where id_proceso = 261;
-- construccion param 261
update av30_proceso.proceso 
   set moneda_construccion = 20201
 where id = -1;

update av30_param_giro.tasa
   set tasa = 1
 where id_proceso = -1
   and tasa = 0.514;

update av30_param_giro.tasa
   set tasa = 0.6
 where id_proceso = -1
   and tasa = 1;

update av30_param_giro.tasa
   set tasa = 0.68
 where id_proceso = -1
   and tasa = 0.6;

update av30_param_giro.tasa
   set tasa = 0.514
 where id_proceso = -1
   and tasa = 0.68;

-- 11/05/2023:

update av30_proceso.proceso s
  join av30_proceso.eac e
        on e.eac = s.eac
  join av30_catastro.predio p
        on p.id_proceso = s.id_catastro
  join av30_simulacion.cuota_base c
        on c.id_proceso = s.id
       and c.rol = p.rol
       and c.es_futuro = 1
   set c.es_futuro = case when e.ano < p.ano_vigencia_desde then 1 else 0 end 
 where s.id >= 228; 

update av30_proceso.proceso s
  join av30_proceso.eac e
        on e.eac = s.eac
  join av30_catastro.predio p
        on p.id_proceso = s.id_catastro
  join av30_simulacion.cuota_semestral c
        on c.id_proceso = s.id
       and c.rol = p.rol
       and c.es_futuro = 1
   set c.es_futuro = case when e.ano < p.ano_vigencia_desde then 1 else 0 end 
 where s.id >= 228; 

-- los valores estaban al 50%

update av30_param_suelo.valor_suelo
   set valor = 2 * valor
 where id_proceso = -1;

-- faltaba este valor 
insert into av30_param_construccion.calidad(
       id_proceso,
       cod_clase,
       calidad,
       valor_pesos)
select id_proceso,
       'SC' cod_clase,
       calidad,
       valor_pesos
  from av30_param_construccion.calidad
 where id_proceso = -1
   and cod_clase = 'SB';

-- cambios a mano en espera de programacion
insert into av30_catastro_ext.predio(
       id_proceso,
       rol)
select p.id_proceso,
       p.rol
  from avaluo30.v_proceso_export s
  join av30_catastro.predio p -- predio catastro
         on p.id_proceso = s.id_catastro;

update av30_catastro_ext.predio pe
  join (
select p.id_proceso,
       p.rol,
       count(*) cnt
  from avaluo30.v_proceso_export s
  join av30_catastro.predio p -- predio catastro
         on p.id_proceso = s.id_catastro
  join av30_catastro.linea l
         on l.id_proceso = s.id_catastro
        and l.rol = p.rol
        and l.tipo_construccion = 1
 group by 1, 2) t
         on t.id_proceso = pe.id_proceso
        and t.rol = pe.rol
   set pe.num_lineas_construccion = cnt;

update av30_catastro_ext.predio pe
  join (
select p.id_proceso,
       p.rol,
       count(*) cnt
  from avaluo30.v_proceso_export s
  join av30_catastro.predio p -- predio catastro
         on p.id_proceso = s.id_catastro
  join av30_catastro.linea l
         on l.id_proceso = s.id_catastro
        and l.rol = p.rol
        and l.tipo_terreno = 1
 group by 1, 2) t
         on t.id_proceso = pe.id_proceso
        and t.rol = pe.rol
   set pe.num_lineas_terreno = cnt;

alter table av30_catastro.predio 
    change superficie superficie decimal(12,2) not null,
    change superficie_terreno superficie_terreno decimal(12,2) not null,
    change superficie_construccion superficie_construccion decimal(12,2) not null,
    change superficie_partes superficie_partes decimal(12,2) not null,
    change volumen_construccion volumen_construccion decimal(12,2) not null;

alter table av30_catastro.predio
    drop column superficie_agregada;

alter table av30_catastro.predio
    add superficie_agregada decimal(12,2) as (coalesce(superficie_partes, superficie_terreno, superficie));

alter table av30_catastro_ext.predio 
    add sector varchar(3);
