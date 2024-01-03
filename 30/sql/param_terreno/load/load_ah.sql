create table av30_stage.area_homogenea (
    vers varchar(1) not null, -- 'V' vigente, 'A' actualizacion, ...
    cod_comuna varchar(5) not null,
    cod_ah varchar(6) not null,
    valor decimal(15,4) not null,
    superficie_minima decimal(12,2),
    superficie_maxima decimal(12,2),
    primary key (vers, cod_comuna, cod_ah)
);

load data infile 'E:/REAV_SNE_2024/param/ah_vigente.csv'
-- load data infile 'import/PLANOS_USUARIO/ah_vigente.csv' 
into table av30_stage.area_homogenea
character set utf8
fields terminated by ';' optionally enclosed by '"'
lines terminated by '\n'
ignore 1 rows
(@llave,
 @eac,
 valor,
 @cod_comuna,
 @dr,
 @comuna,
 cod_ah,
 @valor_unitario,
 @superficie_minima,
 @superficie_maxima,
 @dummy1,
 @dummy2,
 @dummy3,
 @dummy4
)
set 
 vers = 'V',  -- vigente
 cod_comuna = lpad(@cod_comuna, 5, '0'),
 superficie_minima = cast(trim(replace(@superficie_minima, '.', '')) as unsigned),
 superficie_maxima = cast(trim(replace(@superficie_maxima, '.', '')) as unsigned)
 ;

load data infile 'E:/REAV_SNE_2024/param/ah_actualizado.txt'
into table av30_stage.area_homogenea
character set utf8
fields terminated by ';' optionally enclosed by '"'
lines terminated by '\n'
(@linea)
set 
 vers = 'A',  -- actualizado
 cod_comuna = substr(@linea, 1, 5),
 cod_ah = substr(@linea, 6, 6),
 valor = cast(substr(@linea, 12, 8) as unsigned) / 10000.0,
 superficie_minima = cast(substr(@linea, 20, 9) as unsigned),
 superficie_maxima = cast(substr(@linea, 29, 9) as unsigned)
;

load data infile 'E:/REAV_SNE_2024/param/ah_actualizado_2.txt'
into table av30_stage.area_homogenea
character set utf8
fields terminated by ';' optionally enclosed by '"'
lines terminated by '\n'
(@linea)
set 
 vers = '2',  -- actualizado 2
 cod_comuna = substr(@linea, 1, 5),
 cod_ah = substr(@linea, 6, 6),
 valor = cast(substr(@linea, 12, 8) as unsigned) / 10000.0,
 superficie_minima = cast(substr(@linea, 20, 9) as unsigned),
 superficie_maxima = cast(substr(@linea, 29, 9) as unsigned)
;

delete 
  from av30_param_terreno.area_homogenea
 where id_proceso = -1;

insert into av30_param_terreno.area_homogenea(
       id_proceso,
       cod_comuna,
       cod_ah,
       nombre_ah,
       factor,
       superficie_maxima,
       valor_pesos
)
select -1,
       cod_comuna,
       cod_ah,
       cod_ah,
       1,
       superficie_maxima,
       round(valor * 36028.1)
  from av30_stage.area_homogenea
 where vers = 'A';

insert into av30_param_terreno.area_homogenea(
       id_proceso,
       cod_comuna,
       cod_ah,
       nombre_ah,
       factor,
       superficie_maxima,
       valor_pesos
)
select -1,
       v.cod_comuna,
       v.cod_ah,
       v.cod_ah,
       1,
       v.superficie_maxima,
       round(v.valor * 36028.1)
  from av30_stage.area_homogenea v
  left join av30_stage.area_homogenea a
        on a.vers = 'A'
       and a.cod_comuna = v.cod_comuna
       and a.cod_ah = v.cod_ah
 where v.vers = 'V'
   and a.vers is null;

update av30_param_terreno.area_homogenea ah 
  join av30_stage.area_homogenea s
        on s.vers = '2'
       and s.cod_comuna = ah.cod_comuna 
       and s.cod_ah = ah.cod_ah 
   set ah.superficie_maxima = s.superficie_maxima,
       ah.valor_pesos = round(s.valor * 36028.1)
 where ah.id_proceso = -1;

insert into av30_param_terreno.area_homogenea(
       id_proceso,
       cod_comuna,
       cod_ah,
       nombre_ah,
       factor,
       superficie_maxima,
       valor_pesos
)
select -1,
       v.cod_comuna,
       v.cod_ah,
       v.cod_ah,
       1,
       v.superficie_maxima,
       round(v.valor * 36028.1 * 0.6)
  from av30_stage.area_homogenea v
  left join av30_param_terreno.area_homogenea a
        on a.id_proceso = -1
       and a.cod_comuna = v.cod_comuna
       and a.cod_ah = v.cod_ah
 where v.vers = '2'
   and a.id_proceso is null;

----
-- 27/12:

load data infile 'E:/REAV_SNE_2024/param/ah.csv'
into table av30_stage.area_homogenea
character set utf8
fields terminated by ';' optionally enclosed by '"'
lines terminated by '\n'
ignore 1 rows
(@llave,
 @eac,
 @sepna2023,
 @sepna2024,
 @cod_comuna,
 @dr,
 @comuna,
 cod_ah,
 valor,
 @superficie_minima,
 @superficie_maxima,
 @dummy1,
 @dummy2,
 @dummy3,
 @dummy4
)
set 
 vers = 'N',  -- nuevo
 cod_comuna = lpad(@cod_comuna, 5, '0'),
 superficie_minima = cast(trim(replace(@superficie_minima, '.', '')) as unsigned),
 superficie_maxima = cast(trim(replace(@superficie_maxima, '.', '')) as unsigned)
 ;

delete 
  from av30_param_terreno.area_homogenea
 where id_proceso = -1;

insert into av30_param_terreno.area_homogenea(
       id_proceso,
       cod_comuna,
       cod_ah,
       nombre_ah,
       factor,
       superficie_maxima,
       valor_pesos
)
select -1,
       cod_comuna,
       cod_ah,
       cod_ah,
       1,
       superficie_maxima,
       valor
  from av30_stage.area_homogenea;
