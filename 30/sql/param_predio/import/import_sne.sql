delete 
  from av30_param_predio.sne
 where id_proceso = -1;

load data infile 'E:/Reavaluo_SNE_2023/REAV_AGRICOLA_2024/data/sne.csv'
-- load data infile 'import/param/sne.csv'
into table av30_param_predio.sne
character set utf8
fields terminated by ';'
lines terminated by '\n'
ignore 1 rows
(
    @tipo,
    @periodo,
    @comuna,
    @dr,
    @nombre_comuna,
    @manzana,
    @predio,
    -- @direccion,
    @destino,
    @avaluo,
    @sobretasa,
    @eac,
    @existencia,
    @tian,
    @padre_hijo,
    @avaluo_global,
    @estado,
    @observacion
)
set rol = concat(lpad(@comuna,  5, '0'),
                 lpad(@manzana, 5, '0'),
                 lpad(@predio,  5, '0'));

-- otra version
load data infile 'E:/Reavaluo_SNE_2023/REAV_AGRICOLA_2024/data/sne.csv'
-- load data infile 'import/param/sne.csv'
into table av30_param_predio.sne
character set utf8
fields terminated by ';'
lines terminated by '\n'
ignore 1 rows
(
    @comuna,
    @manzana,
    @predio,
    ubicacion,
    cambio_ubicacion,
    aplica_reavaluo,
    aplica_sobretasa,
    avaluo,
    sobretasa
)
set rol = concat(lpad(@comuna,  5, '0'),
                 lpad(@manzana, 5, '0'),
                 lpad(@predio,  5, '0'));
