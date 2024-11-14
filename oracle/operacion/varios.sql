-- 2024/11/12:

-- cambios temporales en ano_exencion para probar recalculo avaluo exento vigente
update avl_proceso.exencion_predio set ano_exencion = 2024 where id_proceso = 41 and rol_cnp = '011010002200028' and cod_exencion = '113';
update avl_proceso.exencion_predio set ano_exencion = 2024 where id_proceso = 41 and rol_cnp = '124010000600001' and cod_exencion = '113';
update avl_proceso.exencion_predio set ano_exencion = 2024 where id_proceso = 41 and rol_cnp = '131010023470008' and cod_exencion = '168';

-- reposicion valores originales
update avl_proceso.exencion_predio set ano_exencion = 2055 where id_proceso = 41 and rol_cnp = '011010002200028' and cod_exencion = '113';
update avl_proceso.exencion_predio set ano_exencion = 2055 where id_proceso = 41 and rol_cnp = '124010000600001' and cod_exencion = '113';
update avl_proceso.exencion_predio set ano_exencion = 2055 where id_proceso = 41 and rol_cnp = '131010023470008' and cod_exencion = '168';