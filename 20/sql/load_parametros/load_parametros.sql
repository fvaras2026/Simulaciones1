use avaluo20;

-- carga tablas de parametros

-- source sql/load_parametros/load_brsimajustes.sql;  -- -> factor_frente_fondo (a mano por ahora, chico)
source sql/load_parametros/load_brsimaltura.sql;      -- -> factor_altura
-- source sql/load_parametros/load_brsimca.sql;       -- -> calidad_linea       (a mano por ahora, vacio)
source sql/load_parametros/load_brsimcfccom.sql;      -- -> factor_comercial
-- source sql/load_parametros/load_brsimclco.sql;     --    (vacio)
source sql/load_parametros/load_brsimcoefsup.sql;     -- -> factor_superficie
-- pendiente carga de clases
source sql/load_parametros/load_brsimcons.sql;        -- -> calidad
source sql/load_parametros/load_brsimdoslineas.sql;   -- -> datos_linea_terreno
-- pendiente carga de grupos comunales
source sql/load_parametros/load_brsimeac.sql;         -- -> comuna_grupo_comunal
-- source sql/load_parametros/load_brsimfag.sql;      -- -> factor_avaluo_global (a mano por ahora, chico)
source sql/load_parametros/load_brsimfpiso.sql;       -- -> piso_comuna
-- source sql/load_parametros/load_brsimparcoefs.sql; -- -> factor para coeficiente superficie, mantencion? pendiente
source sql/load_parametros/load_brsimplacomu.sql;     -- -> ubicacion_ah
source sql/load_parametros/load_brsimplamanz.sql;     -- -> datos_linea_terreno
source sql/load_parametros/load_brsimplapred.sql;     -- -> datos_linea_terreno
source sql/load_parametros/load_brsimsobretasa.sql;   -- -> brsimsobretasa
-- source sql/load_parametros/load_brsimtasas.sql;    -- -> simulacion.tasa_menor/tasa_mayor (a mano por ahora, chico)
-- source sql/load_parametros/load_brsimvalorpc.sql;  -- -> simulacion.factor_pc (a mano por ahora, chico)
source sql/load_parametros/load_brsnecoef.sql;        -- -> factor_ah
source sql/load_parametros/load_brsneterr.sql;        -- -> area_homogenea
source sql/load_parametros/load_brtmpadumay.sql;      -- -> beneficio_adulto_mayor
source sql/load_parametros/load_brtmpnosne.sql;       -- -> brtmpnosne
source sql/load_parametros/load_brtmprebdfl2.sql;     -- -> dfl2
-- source sql/load_parametros/load_brtrnfac.sql;      -- -> simulacion.factor_linea_construccion (a mano por ahora, chico)
-- source sql/load_parametros/load_brtrnfat.sql;      -- -> simulacion.factor_linea_terreno (a mano por ahora, chico)

insert into log(texto) values('load_parametros.sql: load parametros realizado');
commit;
