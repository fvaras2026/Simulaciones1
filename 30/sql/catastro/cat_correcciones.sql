delimiter ;
drop procedure if exists avaluo30.cat_correcciones;
drop procedure if exists avaluo30.cat_correcciones_agricola_2024;
drop procedure if exists avaluo30.cat_correcciones_sne_2024;

delimiter //

-- ej uso: call cat_insert('17', date'2023-12-02', 'catastro SNE 2023/12/02');

create 
-- definer = jnavarro 
procedure avaluo30.cat_correcciones(
    p_id_catastro int
) modifies sql data
begin
    declare l_serie varchar(1);
    declare l_detalle varchar(10);
    declare l_ano decimal(4,0);

    select eac.serie,
           eac.detalle,
           eac.ano
      into l_serie,
           l_detalle,
           l_ano
      from av30_catastro.catastro c 
      join av30_proceso.eac eac
            on eac.eac = c.eac
     where c.id = p_id_catastro;

    if l_ano = 2024 and l_serie = 'A' then
        call cat_correcciones_agricola_2024(p_id_catastro);
    elseif l_ano = 2024 and l_serie = 'N' and l_detalle = 'SNE' then
        call cat_correcciones_sne_2024(p_id_catastro);
    end if;
end;
//

create 
-- definer = jnavarro 
procedure avaluo30.cat_correcciones_agricola_2024(
    p_id_catastro int
) modifies sql data
begin
    -- TODO: refactoring de determinacion tipo SNE, esto es raro...
    update av30_catastro.predio p 
      join av30_catastro.y_predio y
            on y.id_proceso = 227
           and y.rol = p.rol
       set p.tipo_sne = y.tipo_sne 
     where p.id_catastro = p_id_catastro;

    update av30_catastro.predio 
       set avaluo_exento = avaluo_exento_dw 
     where id_catastro = p_id_catastro
       and coalesce(avaluo_exento_dw, 0) <> coalesce(avaluo_exento, 0)
       and avaluo_exento is null;

    update av30_catastro.predio p
       set p.superficie_terreno = p.superficie_terreno / 10000.0,
           p.superficie = p.superficie / 10000.0
     where p.id_catastro = p_id_catastro
       and p.rol in ('043030027000551', '063020031200013')
       and p.superficie_terreno > 1000;

    update av30_catastro.linea l
       set l.superficie = l.superficie / 10000.0
     where l.id_catastro = p_id_catastro
       and l.rol in ('043030027000551', '063020031200013')
       and l.tipo_terreno = 1
       and l.superficie > 1000;

    update av30_catastro.linea l 
       set l.cod_clase = '28'
     where l.id_catastro = p_id_catastro
       and l.tipo_terreno = 1
       and l.cod_clase = '29';

    update av30_catastro.linea l 
       set l.sector = '1'
     where l.id_catastro = p_id_catastro
       and l.tipo_terreno = 1
       and (l.sector = '0' or
           (l.sector = '2' and l.cod_comuna_cnp in ('12101', '12202')));

    update av30_catastro.linea l 
       set l.factor_excepcion = null
     where l.id_catastro = p_id_catastro
       and l.factor_excepcion = 0;

    update av30_catastro.linea
       set sector = '1'
     where id_catastro = p_id_catastro
       and rol in ('071080063300079',
                   '073100026200029',
                   '084090264100037',
                   '103030115300291'
                   '103040125600219',
                   '103040125600220',
                   '104040017200338',
                   '104060121500130')
       and tipo_terreno = 1
       and num_linea = 1;

    update av30_catastro.linea
       set cod_clase = '6'
     where id_catastro = p_id_catastro
       and rol in ('073100026200029',
                   '103030115300291')
       and tipo_terreno = 1
       and num_linea = 1;

    update av30_catastro.linea
       set cod_clase = '3'
     where id_catastro = p_id_catastro
       and rol in ('103040125600219',
                   '103040125600220')
       and tipo_terreno = 1
       and num_linea = 1;

    update av30_catastro.linea
       set cod_clase = '4'
     where id_catastro = p_id_catastro
       and rol in ('104040017200338',
                   '104060121500130')
       and tipo_terreno = 1
       and num_linea = 1;
end;
//

create 
-- definer = jnavarro 
procedure avaluo30.cat_correcciones_sne_2024(
    p_id_catastro int
) modifies sql data
begin
    -- entender por que se eliminan estos predios...
    delete
      from av30_catastro.predio
     where id_catastro = p_id_catastro
       and rol in ('084011153570007',
                   '084011153570008',
                   '146010270670001',
                   '146010270670002');

    update av30_catastro.predio p
      join av30_stage.predio s
            on s.rol = p.rol
           and s.peac_ind_copropiedad = 'C' 
       set p.tiene_bien_comun = 1
     where p.id_catastro = p_id_catastro
       and coalesce(p.tiene_bien_comun, 0) <> 1;

    -- bien comun que no esta asi en el catastro
    update av30_catastro.predio p 
       set p.tipo = 'BC',
           tiene_bien_comun = null
     where p.id_catastro = p_id_catastro
       and p.rol = '052010046390001';

    update av30_catastro.predio p
      join av30_stage.predio s
            on s.rol = p.rol
           and s.peac_ind_padre_hijo = 'P' 
       set p.tipo = 'RP'
     where p.id_catastro = p_id_catastro;

    update av30_catastro.predio p
      join av30_stage.predio s
            on s.rol = p.rol
           and s.peac_ind_padre_hijo = 'H' 
       set p.tipo = 'PA'
     where p.id_catastro = p_id_catastro;

    -- correccion catastro (automatizado, revisar)
    /*
    update av30_catastro.linea
       set factor_excepcion = null
     where id_catastro = p_id_catastro
       and factor_excepcion = 0;
    */

    -- TODO: refactoring de determinacion tipo SNE, esto es raro...
    update av30_catastro.predio p 
      join av30_catastro.y_predio y
            on y.id_proceso = 245
           and y.rol = p.rol
       set p.tipo_sne = y.tipo_sne 
     where p.id_catastro = p_id_catastro;

    update av30_catastro.predio 
       set avaluo_exento = avaluo_exento_dw 
     where id_catastro = p_id_catastro
       and coalesce(avaluo_exento_dw, 0) <> coalesce(avaluo_exento, 0)
       and avaluo_exento is null;
end;
//

delimiter ;
