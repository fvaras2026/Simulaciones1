delimiter ;
drop procedure if exists calcula_contribuciones;

delimiter //
create 
-- definer = jnavarro 
procedure calcula_contribuciones(
    p_eac varchar(10),
    p_simulacion decimal(4,0)
) modifies sql data
begin
end;
//

