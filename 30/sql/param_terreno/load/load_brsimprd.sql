truncate table av30_stage.datos_predio;

load data infile 'E:/Reavaluo_SNE_2023/RAV_SNE_2024/MANTENEDOR_20231227/BRSIMPRD.txt' 
-- load data infile 'import/PLANOS_USUARIO/BRSIMPLAPRED.txt' 
into table av30_stage.datos_predio
character set utf8
fields terminated by '|'
lines terminated by '\n'
(@linea)
set 
 rol = substr(@linea, 1, 15),
 cod_ah = substr(@linea, 16, 6),
 factor_guia_terreno = convert(substr(@linea, 22, 4), decimal(4)) / 100.0,
 factor_excepcion = convert(substr(@linea, 26, 4), decimal(4)) / 100.0,
 cod_excepcion = substr(@linea, 30, 2);

delete 
  from av30_param_terreno.datos_linea
 where id_proceso = -1
   and rol is not null
   and num_linea is null;

insert into av30_param_terreno.datos_linea(
       rol,
       cod_ah,
       cod_excepcion,
       factor_excepcion,
       factor_guia_terreno
)
select d.rol,
       d.cod_ah,
       d.cod_excepcion,
       d.factor_excepcion,
       d.factor_guia_terreno
  from av30_stage.datos_predio d
  left join av30_general.rol_cambio_comuna rcc 
        on rcc.rol_actual = d.rol
  join av30_catastro.predio p 
        on p.id_proceso = 163
       and p.rol = coalesce(rcc.rol_cnp, d.rol);

update av30_param_terreno.datos_linea dl 
   set factor_excepcion = null
 where id_proceso = -1
   and factor_excepcion = 0;

-- actualizacion de av30_param_terreno.datos_linea
-- obtencion de diferencias con stage
select l.rol,
       l.cod_ah,
       d.cod_ah,
       l.cod_excepcion,
       d.cod_excepcion,
       l.factor_excepcion,
       d.factor_excepcion,
       l.factor_guia_terreno,
       d.factor_guia_terreno 
  from av30_param_terreno.datos_linea l
  join av30_catastro.predio p 
        on p.id_proceso = 163
       and p.rol = l.rol
  join av30_stage.datos_predio d
        on l.rol = d.rol
       and (coalesce(l.cod_ah, '-') <> coalesce(d.cod_ah, '-') or
            coalesce(l.cod_excepcion, '-') <> coalesce(d.cod_excepcion, '-') or
            coalesce(l.factor_excepcion, -1) <> coalesce(d.factor_excepcion, -1) or
            coalesce(l.factor_guia_terreno, -1) <> coalesce(d.factor_guia_terreno, -1) 
       )
 where l.id_proceso = -1
   and l.num_linea is null;

-- visualizacion de las diferencias, para poder verificar el cambio luego de que se realiza
select l.rol,
       l.cod_ah,
       d.cod_ah,
       l.cod_excepcion,
       d.cod_excepcion,
       l.factor_excepcion,
       d.factor_excepcion,
       l.factor_guia_terreno,
       d.factor_guia_terreno 
  from av30_param_terreno.datos_linea l
  join av30_catastro.predio p 
        on p.id_proceso = 163
       and p.rol = l.rol
  join av30_stage.datos_predio d
        on l.rol = d.rol
 where l.id_proceso = -1
   and l.rol in (
             '103010213200055',
             '103010720000025',
             '103010720000026',
             '103010720000027',
             '103010754600041',
             '141090116500048',
             '141090119500122',
             '141090119500602',
             '141090119500603'
   )
   and l.num_linea is null
 order by l.rol;
  
-- modificacion de datos
update av30_param_terreno.datos_linea l
  join av30_catastro.predio p 
        on p.id_proceso = 163
       and p.rol = l.rol
  join av30_stage.datos_predio d
        on l.rol = d.rol
       and (coalesce(l.cod_ah, '-') <> coalesce(d.cod_ah, '-') or
            coalesce(l.cod_excepcion, '-') <> coalesce(d.cod_excepcion, '-') or
            coalesce(l.factor_excepcion, -1) <> coalesce(d.factor_excepcion, -1) or
            coalesce(l.factor_guia_terreno, -1) <> coalesce(d.factor_guia_terreno, -1) 
       )
   set l.cod_ah = d.cod_ah,
       l.cod_excepcion = d.cod_excepcion,
       l.factor_excepcion = d.factor_excepcion,
       l.factor_guia_terreno = d.factor_guia_terreno 
 where l.id_proceso = -1
   and l.num_linea is null;