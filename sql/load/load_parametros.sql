-- carga tablas de parametros

-- source sql/load/load_brsimajustes.sql;  -- -> factor_frente_fondo (a mano por ahora, chico)
source sql/load/load_brsimaltura.sql;      -- -> factor_altura
-- source sql/load/load_brsimca.sql;       -- -> calidad_linea       (a mano por ahora, vacio)
source sql/load/load_brsimcfccom.sql;      -- -> factor_comercial
-- source sql/load/load_brsimclco.sql;     --    (vacio)
source sql/load/load_brsimcoefsup.sql;     -- -> factor_superficie
source sql/load/load_brsimcons.sql;        -- -> calidad
source sql/load/load_brsimdoslineas.sql;   -- -> datos_linea_terreno
source sql/load/load_brsimeac.sql;         -- -> comuna_grupo_comunal
-- source sql/load/load_brsimfag.sql;      -- -> factor_avaluo_global (a mano por ahora, chico)
source sql/load/load_brsimfpiso.sql;       -- -> piso_comuna
-- source sql/load/load_brsimparcoefs.sql; -- -> factor para coeficiente superficie, mantencion? pendiente
source sql/load/load_brsimplacomu.sql;     -- -> ubicacion_ah
source sql/load/load_brsimplamanz.sql;     -- -> datos_linea_terreno
source sql/load/load_brsimplapred.sql;     -- -> datos_linea_terreno
source sql/load/load_brsimsobretasa.sql;   -- -> brsimsobretasa
-- source sql/load/load_brsimtasas.sql;    -- -> simulacion.tasa_menor/tasa_mayor (a mano por ahora, chico)
-- source sql/load/load_brsimvalorpc.sql;  -- -> simulacion.factor_pc (a mano por ahora, chico)
source sql/load/load_brsnecoef.sql;        -- -> factor_ah
source sql/load/load_brsneterr.sql;        -- -> area_homogenea
source sql/load/load_brtmpadumay.sql;      -- -> beneficio_adulto_mayor
source sql/load/load_brtmpnosne.sql;       -- -> brtmpnosne
source sql/load/load_brtmprebdfl2.sql;     -- -> dfl2
-- source sql/load/load_brtrnfac.sql;      -- -> simulacion.factor_linea_construccion (a mano por ahora, chico)
-- source sql/load/load_brtrnfat.sql;      -- -> simulacion.factor_linea_terreno (a mano por ahora, chico)

insert into log(texto) values('load_parametros.sql: load parametros realizado');
commit;
