delimiter ;

drop procedure if exists avaluo30.crea_comuna_proceso;

delimiter //

create 
-- definer = jnavarro
procedure avaluo30.crea_comuna_proceso(
    p_cod_direccion_regional varchar(5),
    p_cod_comuna varchar(5)
) modifies sql data
begin
    /*
    drop temporary table if exists av30_general.comuna_proceso;

    create temporary table av30_general.comuna_proceso (
        cod_comuna varchar(5) not null,
        primary key (cod_comuna)
    );
    */

    truncate table av30_general.comuna_proceso;

    if p_cod_comuna is not null then
        insert into av30_general.comuna_proceso(cod_comuna) values(p_cod_comuna);
    elseif p_cod_direccion_regional is not null then
        insert into av30_general.comuna_proceso(cod_comuna)
        select codigo
          from av30_general.comuna
         where cod_direccion_regional = p_cod_direccion_regional;
    else
        insert into av30_general.comuna_proceso(cod_comuna)
        select codigo
          from av30_general.comuna;
    end if;
end;
//

delimiter ;
