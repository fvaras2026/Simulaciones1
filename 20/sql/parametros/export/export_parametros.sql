use avaluo20;

-- carga tablas de parametros

source sql/parametros/export/export_ah.sql;                    -- -> area_homogenea
source sql/parametros/export/export_bam.sql;                   -- -> bam
source sql/parametros/export/export_brsimsobretasa.sql;        -- -> brsimsobretasa: sobretasa
source sql/parametros/export/export_brtmpnosne.sql;            -- -> brtmpnosne: nomina SNE
source sql/parametros/export/export_calidad.sql;               -- -> calidad
source sql/parametros/export/export_calidad_pesos.sql;         -- -> calidad_pesos: valor de la calidad, en $
source sql/parametros/export/export_clase.sql;                 -- -> clase
source sql/parametros/export/export_comuna_grupo_comunal.sql;  -- -> calidad_pesos: valor de la calidad, en $
source sql/parametros/export/export_dfl2.sql;                  -- -> dfl2
source sql/parametros/export/export_eac_base.sql;              -- -> eac_base
source sql/parametros/export/export_f_altura.sql;              -- -> factor_altura
source sql/parametros/export/export_f_comercial.sql;           -- -> factor_comercial
source sql/parametros/export/export_f_frente_fondo.sql;        -- -> factor_frente_fondo
source sql/parametros/export/export_f_superficie.sql;          -- -> factor_superficie
source sql/parametros/export/export_frente.sql;                -- -> frente
source sql/parametros/export/export_grupo_comunal.sql;         -- -> grupo_comunal
source sql/parametros/export/export_piso.sql;                  -- -> piso_comuna
source sql/parametros/export/export_proceso_tasa.sql;          -- -> proceso_tasa
source sql/parametros/export/export_proceso_tasa_2.sql;        -- -> proceso_tasa_2
source sql/parametros/export/export_terreno.sql;               -- -> datos_linea_terreno
source sql/parametros/export/export_ubicacion.sql;             -- -> ubicacion
source sql/parametros/export/export_ubicacion_ah.sql;          -- -> ubicacion_ah

insert into log(texto) values('export_parametros.sql: export parametros realizado');
commit;
