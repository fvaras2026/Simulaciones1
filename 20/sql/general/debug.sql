use avaluo20;

delimiter ;
drop procedure if exists debug;

delimiter //

create 
-- definer = jnavarro 
procedure debug(
    p_id_simulacion int,
    p_cod_comuna varchar(5),
    p_prefijo varchar(100)
)
modifies sql data
begin
    declare l_factor decimal(10,6);

    if p_cod_comuna = '01201' then
        select p.factor_exencion
          into l_factor
          from avaluo20.predio p
         where p.id_simulacion = p_id_simulacion
           and p.rol = '012010016900501';
    
        insert into log(id_simulacion, texto) values(p_id_simulacion, 
                                                     concat(p_prefijo,
                                                            ' - factor exencion rol 012010016900501: ', 
                                                            cast(l_factor as char(10))));
    end if;   
end;
//

delimiter ;
