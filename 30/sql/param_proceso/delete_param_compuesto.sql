delimiter ;
drop procedure if exists av30_proceso.delete_param_compuesto;
drop procedure if exists av30_proceso.verifica_param_compuesto_no_usado;

delimiter //
create 
-- definer = jnavarro
procedure av30_proceso.delete_param_compuesto(
    p_id_param int,
    p_nombre_param varchar(100)
) modifies sql data
begin
    declare l_eac varchar(20);
    declare l_nombre_param varchar(100);
    declare l_activo int;

    select eac, nombre, activo
      into l_eac, l_nombre_param, l_activo
      from av30_proceso.param_compuesto
     where id = p_id_param;
    if l_nombre_param is null then
        signal sqlstate '45000' 
        set message_text = 'parámetro no encontrado';
    end if;
    if p_nombre_param <> '*' and l_nombre_param <> p_nombre_param then
        signal sqlstate '45000' 
        set message_text = 'parámetro es de otro tipo';
    end if;

    call av30_proceso.verifica_param_compuesto_no_usado(p_id_param);

    -- en Oracle esto podria manejarse con SQL dinamico
    if l_nombre_param = 'datos_terreno_linea' then
        delete from av30_param_terreno.datos_terreno_linea where id_param = p_id_param;
    end if;
    if l_nombre_param = 'datos_terreno_predio' then
        delete from av30_param_terreno.datos_terreno_predio where id_param = p_id_param;    
    end if;
    if l_nombre_param = 'factor_altura' then
        delete from av30_param_terreno.factor_altura where id_param = p_id_param;    
    end if;
    if l_nombre_param = 'factor_superficie' then
        delete from av30_param_terreno.factor_superficie where id_param = p_id_param;    
    end if;
    if l_nombre_param = 'sne' then
        delete from av30_param_predio.sne where id_param = p_id_param;    
    end if;
    if l_nombre_param = 'ubicacion' then
        delete from av30_param_predio.ubicacion where id_param = p_id_param;    
    end if;
    if l_nombre_param = 'valor_construccion' then
        delete from av30_param_construccion.valor_construccion where id_param = p_id_param;    
    end if;
    if l_nombre_param = 'valor_terreno' then
        delete from av30_param_terreno.valor_terreno where id_param = p_id_param;    
    end if;

    delete 
      from av30_proceso.param_compuesto
     where id = p_id_param;

    if l_activo > 0 then
        update av30_proceso.param_compuesto p
          left join av30_proceso.param_compuesto x
                on x.eac = p.eac
               and x.nombre = p.nombre
               and x.activo = p.activo
               and x.id > p.id
           set p.activo = 1
         where p.eac = l_eac
           and p.nombre = l_nombre_param
           and p.activo = 0
           and x.id is null;
    end if;
end;
//

create 
-- definer = jnavarro
procedure av30_proceso.verifica_param_compuesto_no_usado(
    p_id_param int
)
begin
    declare l_nombre_param varchar(100);
    declare l_id_proceso int;

    select nombre
      into l_nombre_param
      from av30_proceso.param_compuesto
     where id = p_id_param;

    if l_nombre_param = 'datos_terreno_linea' then
        select id into l_id_proceso from av30_proceso.proceso where id_param_datos_terreno_linea = p_id_param;
    end if;
    if l_nombre_param = 'datos_terreno_predio' then
        select id into l_id_proceso from av30_proceso.proceso where id_param_datos_terreno_predio = p_id_param;
    end if;
    if l_nombre_param = 'factor_altura' then
        select id into l_id_proceso from av30_proceso.proceso where id_param_factor_altura = p_id_param;
    end if;
    if l_nombre_param = 'factor_superficie' then
        select id into l_id_proceso from av30_proceso.proceso where id_param_factor_superficie = p_id_param;
    end if;
    if l_nombre_param = 'sne' then
        select id into l_id_proceso from av30_proceso.proceso where id_param_sne = p_id_param;
    end if;
    if l_nombre_param = 'ubicacion' then
        select id into l_id_proceso from av30_proceso.proceso where id_param_ubicacion = p_id_param;
    end if;
    if l_nombre_param = 'valor_construccion' then
        select id into l_id_proceso from av30_proceso.proceso where id_param_valor_construccion = p_id_param;
    end if;
    if l_nombre_param = 'valor_terreno' then
        select id into l_id_proceso from av30_proceso.proceso where id_param_valor_terreno = p_id_param;
    end if;

    if l_id_proceso is not null then
        signal sqlstate '45000' 
        set message_text = 'parámetro utilizado en proceso';
    end if;
end;
//

delimiter ;
