-- 2024/11/12:

-- cambios temporales en ano_exencion para probar recalculo avaluo exento vigente
update avl_proceso.exencion_predio set ano_exencion = 2024 where id_proceso = 41 and rol_cnp = '011010002200028' and cod_exencion = '113';
update avl_proceso.exencion_predio set ano_exencion = 2024 where id_proceso = 41 and rol_cnp = '124010000600001' and cod_exencion = '113';
update avl_proceso.exencion_predio set ano_exencion = 2024 where id_proceso = 41 and rol_cnp = '131010023470008' and cod_exencion = '168';

-- reposicion valores originales
update avl_proceso.exencion_predio set ano_exencion = 2055 where id_proceso = 41 and rol_cnp = '011010002200028' and cod_exencion = '113';
update avl_proceso.exencion_predio set ano_exencion = 2055 where id_proceso = 41 and rol_cnp = '124010000600001' and cod_exencion = '113';
update avl_proceso.exencion_predio set ano_exencion = 2055 where id_proceso = 41 and rol_cnp = '131010023470008' and cod_exencion = '168';

-- 2024/11/25:

-- correccion de predios con rol actual <> rol CNP
merge into avl_catastro.predio p
using avl_general.rol_cambio_comuna rcc
   on (p.rol_cnp = rcc.rol_cnp)
 when matched then update
  set p.cod_comuna_actual = substr(rcc.rol_actual, 1, 5),
      p.manzana_actual = substr(rcc.rol_actual, 6, 5),
      p.predio_actual = substr(rcc.rol_actual, 11, 5);
merge into avl_proceso.predio p
using avl_general.rol_cambio_comuna rcc
   on (p.rol_cnp = rcc.rol_cnp)
 when matched then update
  set p.cod_comuna_actual = substr(rcc.rol_actual, 1, 5),
      p.manzana_actual = substr(rcc.rol_actual, 6, 5),
      p.predio_actual = substr(rcc.rol_actual, 11, 5);

-- actualizacion proceso.superficie_hijos,
-- luego de haber registrado la informacion en catastro
merge into avl_proceso.predio p
using avl_catastro.predio pc
   on (p.rol_cnp = pc.rol_cnp)
 when matched then update
  set p.superficie_hijos = pc.superficie_hijos,
      p.superficie_agregada = pc.superficie_agregada
where pc.superficie_hijos > 0
  and p.superficie_hijos is null; 
