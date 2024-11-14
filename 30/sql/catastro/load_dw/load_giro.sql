truncate table av30_stage.giro;

-- load data infile 'import/catastro/BBRR_GIRO_SEMESTRAL.csv'
load data infile 'E:/Reavaluo_SNE_2023/REAV_SNE_2025/catastro/BBRR_GIRO_SEMESTRAL.csv'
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
set neta_sem = nullif(@neta_sem, 0),
    adicional_sem = nullif(@adicional_sem, 0),
    sobretasa_sem = nullif(@sobretasa_sem, 0),
    sobret_0275_sem = nullif(@sobret_0275_sem, 0),
    aseo_sem = nullif(@aseo_sem, 0)
;
