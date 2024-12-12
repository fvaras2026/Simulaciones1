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

-- 26/11/2025:
-- actualizacion proceso.superficie construccion/terreno/agregada
merge into avl_proceso.predio p
using avl_catastro.predio pc
   on (p.rol_cnp = pc.rol_cnp)
 when matched then update
  set p.superficie_construccion = pc.superficie_construccion,
      p.superficie_agregada = pc.superficie_agregada
where coalesce(p.superficie_construccion, 0) <> coalesce(pc.superficie_construccion, 0);
merge into avl_proceso.predio p
using avl_catastro.predio pc
   on (p.rol_cnp = pc.rol_cnp)
 when matched then update
  set p.superficie_terreno = pc.superficie_terreno,
      p.superficie_agregada = pc.superficie_agregada
where coalesce(p.superficie_terreno, 0) <> coalesce(pc.superficie_terreno, 0);

-- 12/12/2024:

call avl_proceso.reavaluo_pkg.insert_giro(101);  

-- se corrigen casos de comunas exentas
update avl_proceso.giro
   set cuota_sin_alza_gradual = 0
 where id_proceso = 101
   and rol_cnp in ('123010060500588',
                   '123010060500857',
                   '123010061600002',
                   '123010061600003')
   and cuota_sin_alza_gradual > 0;
