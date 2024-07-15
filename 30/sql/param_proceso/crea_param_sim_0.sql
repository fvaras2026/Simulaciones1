delimiter ;

drop procedure if exists avaluo30.crea_param_simulacion_0;

delimiter //
create 
-- definer = jnavarro 
procedure avaluo30.crea_param_simulacion_0(
    p_eac_origen varchar(5),
    p_eac_destino varchar(5)
) modifies sql data
begin
    insert into av30_proceso.param_compuesto(
           id_ref,
           nombre,
           fecha_creacion,
           eac,
           activo,
           descripcion,
           tipo_moneda_montos,
           moneda_montos)
    select coalesce(p.id_ref, p.id) as id_ref,
           p.nombre,
           sysdate() as fecha_creacion,
           p_eac_destino as eac,
           1 as activo,
           concat(p.nombre, ' para EAC ', p_eac_destino, ', simulacion 0') as descripcion,
           p.tipo_moneda_montos,
           p.moneda_montos 
      from av30_proceso.param_compuesto p
     where p.eac = p_eac_origen
       and p.activo = 1;
end;
//

delimiter ;
