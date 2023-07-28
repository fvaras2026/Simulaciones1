truncate table av30_stage.linea_sim;

load data infile 'E:/Reavaluo_SNE_2023/REAV_AGRICOLA_2024/sim00/simlinpre.csv'
into table av30_stage.linea_sim
character set utf8
fields terminated by '|' optionally enclosed by '"'
lines terminated by '\n'
ignore 1 rows
(
       @comuna,
       @manzana,
       @predio,
       @eac,
       tipo,
       num_linea,
       avaluo,
       cod_clase,
       calidad,
       ano_construccion,
       @superficie_volumen,
       numero_piso,
       factor_guia_comercial,
       factor_corrector_comercial,
       factor_otros,
       factor_depreciacion,
       @destino,
       cod_condicion,
       @estado_conservacion,
       @superficie_terreno,
       @tipo_linea_terreno, -- S/T
       sector,
       cod_exencion,
       @cod_suelo,
       factor_guia_terreno,
       factor_corrector_terreno,
       frente,
       fondo,
       @ind_geometria,
       @coef_uso_exclusivo,
       @area_homogenea,
       factor_superficie,
       factor_frente_fondo,
       factor_altura,
       factor_excepcion,
       @cod_factor_excepcional
)
set rol = concat(@comuna, @manzana, @predio),
    superficie = coalesce(@superficie_terreno, @superficie_volumen)
;
