truncate table av30_stage.nomina;

load data infile 'E:/Reavaluo_SNE_2023/REAV_SNE_2025/nomina/20241202/nomina.csv'
into table av30_stage.nomina
character set latin1
fields terminated by ';' optionally enclosed by '"'
lines terminated by '\n'
ignore 1 rows
(
    @nomina_enviada,
    @tipo,
    comuna,
    nombre_comuna,
    conara,
    manzana,
    predio,
    @direccion,
    ubicacion,
    cambio_ubicacion,
    @tipo_documento,
    @fecha_documento,
    @destino,
    aplica_reavaluo,
    aplica_sobretasa,
    aplica_reavaluo_final,
    aplica_sobretasa_final,
    @codigo_causal,
    @descripcion_causal,
    @genera_ot,
    @documento,
    @fecha,
    @adjunto_documento,
    @documentos_adjuntos,
    avaluo,
    sobretasa
);
