-- 2023/05/09:

delete 
  from av30_param_construccion.calidad 
 where id_proceso = -1;

-- paso temporal a param 140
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
 where id_proceso = 140;

-- construccion param 140
update av30_proceso.proceso 
   set factor_terreno = 1, 
       factor_construccion = 1, 
       moneda_construccion = 20192 
 where id = -1;

-- vuelta a param 232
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
 where id_proceso = 232;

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
