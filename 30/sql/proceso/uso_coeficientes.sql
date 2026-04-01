delimiter ;

-- TODO: eliminar este drop
drop function if exists avaluo30.coeficiente_a_evaluar;

drop function if exists avaluo30.coeficiente_vigente;
drop function if exists avaluo30.get_version_coeficiente_usada;
drop procedure if exists avaluo30.insert_coeficientes_proceso;

delimiter //

create 
-- definer = jnavarro 
-- retorna la version (el parametro) si es que el coeficiente esta vigente, 
-- o null si no lo esta
function avaluo30.coeficiente_vigente(
    p_id_proceso int,
    p_coeficiente varchar(5),
    p_version varchar(30)
) returns varchar(30) deterministic
reads sql data
begin
    declare l_version varchar(30);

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

create 
-- definer = jnavarro 
procedure avaluo30.insert_coeficientes_proceso(
    p_id_proceso int
)
modifies sql data
begin
    -- TODO: completar con otros coeficientes
    insert into av30_simulacion.uso_coeficientes (
           id_proceso,
           -- terreno
           altura,
           frente_fondo,
           guia_terreno,
           superficie,
           -- construccion
           condicion_especial_construccion,
           construccion_altura,
           corrector_comercial,
           guia_comercial,
           grupo_comunal
    ) values (
           p_id_proceso,
           -- terreno
           avaluo30.coeficiente_vigente(p_id_proceso, 'ALTRA', '1'),
           avaluo30.coeficiente_vigente(p_id_proceso, 'FREFO', '1'),
           avaluo30.coeficiente_vigente(p_id_proceso, 'GITER', '1'),
           coalesce(
               avaluo30.coeficiente_vigente(p_id_proceso, 'SUPER', 'tramos'),
               avaluo30.coeficiente_vigente(p_id_proceso, 'SUPER', 'tramos_generica'),
               avaluo30.coeficiente_vigente(p_id_proceso, 'SUPER', 'funcion'),
               avaluo30.coeficiente_vigente(p_id_proceso, 'SUPER', 'funcion_progresiva')
               ),
           -- construccion
           avaluo30.coeficiente_vigente(p_id_proceso, 'CNDEC', '1'),
           avaluo30.coeficiente_vigente(p_id_proceso, 'COALT', '1'),
           avaluo30.coeficiente_vigente(p_id_proceso, 'CRCMR', '1'),
           avaluo30.coeficiente_vigente(p_id_proceso, 'GICMR', '1'),
           avaluo30.coeficiente_vigente(p_id_proceso, 'GRCMN', '1')
    );
end;
//

create 
-- definer = jnavarro 
function avaluo30.get_version_coeficiente_usada(
    p_id_proceso int,
    p_coeficiente varchar(5)
) returns varchar(30) deterministic
begin
    declare l_version varchar(30);

    select case p_coeficiente
               -- terreno
               when 'ALTRA' then uc.altura
               when 'FREFO' then uc.frente_fondo
               when 'GITER' then uc.guia_terreno
               when 'SUPER' then uc.superficie
               -- construccion
               when 'CNDEC' then uc.condicion_especial_construccion
               when 'COALT' then uc.construccion_altura
               when 'CRCMR' then uc.corrector_comercial
               when 'GICMR' then uc.guia_comercial
               when 'GRCMN' then uc.grupo_comunal
               else null
           end
      into l_version
      from av30_simulacion.uso_coeficientes uc
     where uc.id_proceso = p_id_proceso;

    return l_version;
end;
//

delimiter ;
