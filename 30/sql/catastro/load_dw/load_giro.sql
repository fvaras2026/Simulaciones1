truncate table av30_stage.giro;

-- load data infile 'import/catastro/BBRR_GIRO_SEMESTRAL.csv'
load data infile 'E:/Reavaluo_SNE_2023/PLANOS_CATASTRO_BBRR/BBRR_GIRO_SEMESTRAL.csv'
into table av30_stage.giro
character set latin1
fields terminated by '|' optionally enclosed by '"'
lines terminated by '\n'
ignore 1 rows
(
    comuna_actual,
    manzana_actual,
    predio_actual,
    @neta_sem,
    @adicional_sem,
    @sobretasa_sem,
    @sobret_0275_sem,
    @aseo_sem
)
set neta_sem = nullif(@neta_sem, ''),
    adicional_sem = nullif(@adicional_sem, ''),
    sobretasa_sem = nullif(@sobretasa_sem, ''),
    sobret_0275_sem = nullif(@sobret_0275_sem, ''),
    aseo_sem = nullif(@aseo_sem, '')
;
