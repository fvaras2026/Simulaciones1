delimiter ;
drop function if exists avaluo30.coeficiente_a_evaluar;

delimiter //

create 
-- definer = jnavarro 
function avaluo30.coeficiente_a_evaluar(
    p_id_proceso int,
    p_coeficiente varchar(5)
) returns int
reads sql data
begin
    declare l_ano_eac int;
    declare l_ano_inicio int;
    declare l_ano_fin int;

    select case when pp.es_simulacion0 = 0 
                then eac.ano 
                else eab.ano 
           end,
           uc.ano_inicio,
           uc.ano_fin
      into l_ano_eac,
           l_ano_inicio,
           l_ano_fin
      from av30_proceso.proceso s
      join av30_proceso.param_proceso pp 
            on pp.id = s.id_param_proceso
      join av30_proceso.eac eac 
            on eac.eac = s.eac
      join av30_proceso.eac eab
            on eab.eac = eac.eac_base
      join av30_proceso.uso_coeficiente uc
            on uc.coeficiente = p_coeficiente
           and uc.serie in ('*', eac.serie)
           and uc.detalle in ('*', eac.detalle)
     where s.id = p_id_proceso;

    if l_ano_eac is null then -- TODO: para Oracle, atrapar excepcion NO_DATA_FOUND
        -- no hay filtros, el coeficiente se procesa
        return 1;
    end if;
    
    -- hay filtros, se ve si coeficiente aplica en periodo definido
    if coalesce(l_ano_inicio, 1900) <= l_ano_eac and l_ano_eac <= coalesce(l_ano_fin, 3000) then
        return 1;
    else
        return 0;
    end if;
end;
//

delimiter ;
