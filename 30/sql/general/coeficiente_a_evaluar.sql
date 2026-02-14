delimiter ;
drop function if exists avaluo30.coeficiente_a_evaluar;

delimiter //

create 
-- definer = jnavarro 
function avaluo30.coeficiente_a_evaluar(
    p_id_proceso int,
    p_coeficiente varchar(5),
    p_version varchar(10)
) returns varchar(10) deterministic
reads sql data
begin
    declare l_version varchar(10);

    select c.vers
      into l_version
      from av30_proceso.proceso s
      join av30_proceso.param_proceso pp 
            on pp.id = s.id_param_proceso
      join av30_proceso.eac eac 
            on eac.eac = s.eac
      join av30_proceso.eac eab
            on eab.eac = eac.eac_base
      join av30_proceso.coeficiente c
            on c.coeficiente = p_coeficiente
           and c.serie in ('*', eac.serie)
           and c.detalle in ('*', eac.detalle)
           and c.vers = p_version
           and case when pp.es_simulacion0 = 0 then eac.ano else eab.ano end 
               between coalesce(c.ano_inicio, 0) and coalesce(c.ano_fin, 3000) 
     where s.id = p_id_proceso;

    return l_version;
end;
//

delimiter ;
