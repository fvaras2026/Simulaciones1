-- import tablas de parametros
source sql/parametros/import/import_ah.sql;                    -- -> area_homogenea
source sql/parametros/import/import_bam.sql;                   -- -> bam
source sql/parametros/import/import_brsimsobretasa.sql;        -- -> brsimsobretasa: sobretasa
source sql/parametros/import/import_brtmpnosne.sql;            -- -> brtmpnosne: nomina SNE
source sql/parametros/import/import_calidad.sql;               -- -> calidad
source sql/parametros/import/import_calidad_pesos.sql;         -- -> calidad_pesos: valor de la calidad, en $
source sql/parametros/import/import_clase.sql;                 -- -> clase
source sql/parametros/import/import_comuna_grupo_comunal.sql;  -- -> calidad_pesos: valor de la calidad, en $
source sql/parametros/import/import_dfl2.sql;                  -- -> dfl2
source sql/parametros/import/import_eac_base.sql;              -- -> eac_base
source sql/parametros/import/import_f_altura.sql;              -- -> factor_altura
source sql/parametros/import/import_f_comercial.sql;           -- -> factor_comercial
source sql/parametros/import/import_f_frente_fondo.sql;        -- -> factor_frente_fondo
source sql/parametros/import/import_f_superficie.sql;          -- -> factor_superficie
source sql/parametros/import/import_frente.sql;                -- -> frente
source sql/parametros/import/import_grupo_comunal.sql;         -- -> grupo_comunal
source sql/parametros/import/import_piso.sql;                  -- -> piso_comuna
source sql/parametros/import/import_proceso_tasa.sql;          -- -> proceso_tasa
source sql/parametros/import/import_proceso_tasa_2.sql;        -- -> proceso_tasa_2
source sql/parametros/import/import_terreno.sql;               -- -> datos_linea_terreno
source sql/parametros/import/import_ubicacion.sql;             -- -> ubicacion
source sql/parametros/import/import_ubicacion_ah.sql;          -- -> ubicacion_ah

insert into log(texto) values('import_parametros.sql: import parametros realizado');
commit;
